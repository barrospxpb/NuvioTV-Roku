function Http_Transfer(url as string, port as object, ua = "" as string) as object
    t = CreateObject("roUrlTransfer")
    t.SetUrl(url)
    t.SetPort(port)
    t.EnableEncodings(true)
    t.RetainBodyOnError(true)
    t.AddHeader("Accept", "application/json")
    if ua <> ""
        t.AddHeader("User-Agent", ua)
    else if Instr(1, url, "api.trakt.tv") > 0
        t.AddHeader("User-Agent", "Nuvio/" + CreateObject("roAppInfo").GetVersion())
    else
        t.AddHeader("User-Agent", "Mozilla/5.0 (Roku) NuvioTV/1.0")
    end if
    if LCase(Left(url, 6)) = "https:"
        t.SetCertificatesFile("common:/certs/ca-bundle.crt")
        t.InitClientCertificates()
    end if
    return t
end function

' Add-on request etiquette: no proxy, no spoofed IP, no retries on denial.
' Only protocol JSON routes are guarded; other service APIs keep their policy.
function Http_AddonHost(url as string) as string
    clean = url.Split("?")[0]
    re = CreateObject("roRegex", "^https?://([^/@:?# ]+)(:[0-9]+)?(/[^?#]*)$", "i")
    parts = re.Match(clean)
    if parts.Count() < 4 then return ""
    path = LCase(parts[3])
    if Right(path, 5) <> ".json" then return ""
    if Right(path, 14) = "/manifest.json" then return LCase(parts[1])
    for each resource in ["/catalog/", "/meta/", "/stream/", "/subtitles/"]
        if Instr(1, path, resource) > 0 then return LCase(parts[1])
    end for
    return ""
end function

function Http_ProviderPause(host as string) as integer
    if host = "" then return 0
    sec = CreateObject("roRegistrySection", "addon_network_pause")
    if sec = invalid then return 0
    if not sec.Exists(host) then return 0
    entry = ParseJson(sec.Read(host))
    if type(entry) <> "roAssociativeArray" then return 0
    now = CreateObject("roDateTime").AsSeconds()
    if ToInt(entry.untilTime, 0) > now then return ToInt(entry.code, 0)
    return 0
end function

sub Http_RecordProviderStatus(host as string, msg as object)
    if host = "" then return
    code = msg.GetResponseCode()
    if code <> 401 and code <> 403 and code <> 429 then return
    seconds = 86400
    if code = 429 then seconds = 3600
    heads = msg.GetResponseHeaders()
    if type(heads) = "roAssociativeArray"
        for each k in heads
            if LCase(k) = "retry-after"
                value = Str_Any(heads[k]).Trim()
                if CreateObject("roRegex", "^[0-9]{1,8}$", "").IsMatch(value)
                    delay = value.ToInt()
                    if delay > seconds then seconds = delay
                else if code = 429
                    ' Date-form Retry-After: conservative pause, no immediate retry.
                    seconds = 86400
                end if
            end if
        end for
    end if
    sec = CreateObject("roRegistrySection", "addon_network_pause")
    if sec = invalid then return
    untilTime = CreateObject("roDateTime").AsSeconds() + seconds
    if sec.Exists(host)
        old = ParseJson(sec.Read(host))
        if type(old) = "roAssociativeArray" and ToInt(old.untilTime, 0) > untilTime then return
    end if
    sec.Write(host, FormatJson({ code: code, untilTime: untilTime }))
    sec.Flush()
    print "[AddonNetwork] HTTP "; code; " - provider paused; no automatic retry"
end sub

function Http_HostReady(host as string, active as object, lastStart as object, now as integer) as boolean
    if host = "" then return true
    for each key in active
        if active[key].host = host then return false
    end for
    if lastStart.DoesExist(host)
        if now - lastStart[host] < 750 then return false
    end if
    return true
end function

function Http_JobUrl(job as dynamic) as string
    if type(job) = "roAssociativeArray" then return Str_Of(job.url)
    return Str_Of(job)
end function

' Complete duplicate requests without performing another network operation.
' Copy results before callbacks: Home_OnResult is allowed to clear its slot.
sub Http_BatchComplete(index as integer, aliases as object, data as object, diag as object, codes as object, hook as dynamic)
    for each aliasIndex in aliases[index]
        data[aliasIndex] = data[index]
        diag[aliasIndex] = diag[index]
        codes[aliasIndex] = codes[index]
    end for
    if hook <> invalid
        hook(index, data, diag)
        for each aliasIndex in aliases[index]
            hook(aliasIndex, data, diag)
        end for
    end if
end sub

function Http_FetchJsonAll(urls as object, timeoutMs as integer) as object
    return Http_Fetch(urls, timeoutMs, 0).data
end function

function Http_FetchJson(url as string, timeoutMs as integer) as dynamic
    return Http_Fetch([url], timeoutMs, 0).data[0]
end function

function Http_Fetch(urls as object, timeoutMs as integer, metaLimit as integer) as object
    return Http_FetchHook(urls, timeoutMs, metaLimit, 6, invalid)
end function

function Http_FetchHook(urls as object, timeoutMs as integer, metaLimit as integer, concurrency as integer, hook as dynamic) as object
    data = []
    diag = []
    codes = []
    for i = 0 to urls.Count() - 1
        data.Push(invalid)
        diag.Push(L("Sin respuesta"))
        codes.Push(0)
    end for
    port = CreateObject("roMessagePort")
    active = {}
    lastStart = {}
    pending = []
    aliases = []
    leaders = CreateObject("roAssociativeArray")
    leaders.SetModeCaseSensitive()
    for i = 0 to urls.Count() - 1
        aliases.Push([])
        job = urls[i]
        url = Http_JobUrl(job)
        host = Http_AddonHost(url)
        if host <> "" and type(job) <> "roAssociativeArray"
            if leaders.DoesExist(url)
                aliases[leaders[url]].Push(i)
            else
                leaders[url] = i
                pending.Push({ index: i, host: host })
            end if
        else
            pending.Push({ index: i, host: host })
        end if
    end for
    clock = CreateObject("roTimespan")
    while true
        queueIndex = 0
        while active.Count() < concurrency and queueIndex < pending.Count()
            nextJob = pending[queueIndex]
            index = nextJob.index
            host = nextJob.host
            pauseCode = Http_ProviderPause(host)
            if pauseCode <> 0
                pending.Delete(queueIndex)
                codes[index] = pauseCode
                diag[index] = L("Error HTTP ") + pauseCode.ToStr()
                Http_BatchComplete(index, aliases, data, diag, codes, hook)
            else if Http_HostReady(host, active, lastStart, clock.TotalMilliseconds())
                pending.Delete(queueIndex)
                job = urls[index]
                t = Http_Transfer(Http_JobUrl(job), port)
                if type(job) = "roAssociativeArray"
                    if type(job.headers) = "roAssociativeArray"
                        for each k in job.headers
                            t.AddHeader(k, job.headers[k])
                        end for
                    end if
                end if
                if host <> "" then lastStart[host] = clock.TotalMilliseconds()
                if t.AsyncGetToString()
                    active[t.GetIdentity().ToStr()] = { transfer: t, index: index, started: clock.TotalMilliseconds(), host: host }
                else
                    diag[index] = L("No se pudo iniciar la conexión")
                    Http_BatchComplete(index, aliases, data, diag, codes, hook)
                end if
            else
                queueIndex = queueIndex + 1
            end if
        end while
        if active.Count() = 0 and pending.Count() = 0 then exit while
        msg = wait(250, port)
        while msg <> invalid
            if type(msg) = "roUrlEvent" and msg.GetInt() = 1
                key = msg.GetSourceIdentity().ToStr()
                job = active[key]
                if job <> invalid
                    active.Delete(key)
                    code = msg.GetResponseCode()
                    codes[job.index] = code
                    Http_RecordProviderStatus(job.host, msg)
                    if code = 200
                        body = msg.GetString()
                        parsed = invalid
                        if body <> "" then parsed = Json_Parse(body)
                        body = invalid
                        if parsed = invalid
                            diag[job.index] = L("Respuesta no es JSON válido")
                        else
                            if metaLimit > 0 then parsed = Http_TrimMetas(parsed, metaLimit)
                            data[job.index] = parsed
                            diag[job.index] = "ok"
                        end if
                    else if code < 0
                        diag[job.index] = L("Error de red: ") + msg.GetFailureReason()
                    else
                        diag[job.index] = L("Error HTTP ") + code.ToStr()
                    end if
                    Http_BatchComplete(job.index, aliases, data, diag, codes, hook)
                end if
            end if
            msg = port.GetMessage()
        end while
        if hook <> invalid then hook(-1, data, diag)
        now = clock.TotalMilliseconds()
        for each key in active.Keys()
            if now - active[key].started > timeoutMs
                active[key].transfer.AsyncCancel()
                diag[active[key].index] = L("Tardó demasiado en responder")
                index = active[key].index
                active.Delete(key)
                Http_BatchComplete(index, aliases, data, diag, codes, hook)
            end if
        end for
    end while
    return { data: data, diag: diag, codes: codes }
end function

function Http_TrimMetas(parsed as dynamic, limit as integer) as dynamic
    if type(parsed) <> "roAssociativeArray" or type(parsed.metas) <> "roArray" then return parsed
    keep = ["id", "imdb_id", "type", "name", "poster", "posterShape", "background", "description", "releaseInfo", "released", "imdbRating", "genres", "logo", "runtime"]
    out = []
    for each meta in parsed.metas
        if out.Count() >= limit then exit for
        if type(meta) = "roAssociativeArray"
            slim = {}
            for each k in keep
                if meta.DoesExist(k) then slim[k] = meta[k]
            end for
            out.Push(slim)
        end if
    end for
    return { metas: out }
end function

function Http_Request(method as string, url as string, headers as object, body as dynamic, timeoutMs as integer) as object
    host = Http_AddonHost(url)
    pauseCode = Http_ProviderPause(host)
    if pauseCode <> 0 then return { code: pauseCode, body: "", json: invalid }
    port = CreateObject("roMessagePort")
    ua = ""
    if headers.DoesExist("User-Agent") then ua = Str_Of(headers["User-Agent"])
    t = Http_Transfer(url, port, ua)
    t.SetRequest(method)
    for each k in headers
        if k <> "User-Agent" then t.AddHeader(k, headers[k])
    end for
    payload = ""
    if body <> invalid
        if IsStr(body)
            payload = body
        else
            payload = FormatJson(body)
        end if
        if not headers.DoesExist("Content-Type") then t.AddHeader("Content-Type", "application/json")
    end if
    started = false
    if method = "GET"
        started = t.AsyncGetToString()
    else
        started = t.AsyncPostFromString(payload)
    end if
    result = { code: 0, body: "", json: invalid }
    if not started then return result
    msg = wait(timeoutMs, port)
    if type(msg) = "roUrlEvent"
        result.code = msg.GetResponseCode()
        Http_RecordProviderStatus(host, msg)
        result.body = msg.GetString()
        if result.body <> "" then result.json = Json_Parse(result.body)
    else
        t.AsyncCancel()
    end if
    return result
end function
