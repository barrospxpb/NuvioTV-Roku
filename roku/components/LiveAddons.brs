' Live add-on adapter: read-only Stremio catalog/stream protocol.
' No account writes, no persisted playback URLs; keep M3U/Xtream independent.
function LA_IsChannel(kind as string) as boolean
    return kind = "tv" or kind = "channel" or kind = "channels" or kind = "live" or kind = "iptv"
end function

function LA_Http(url as string) as boolean
    low = LCase(url)
    return Left(low, 7) = "http://" or Left(low, 8) = "https://"
end function

function LA_Digest(value as string) as string
    ' Stable non-secret channel key; no simulator-dependent crypto API.
    a = 1
    b = 7
    for i = 1 to Len(value)
        ch = Asc(Mid(value, i, 1))
        a = (a * 31 + ch) mod 65521
        b = (b * 131 + ch) mod 65519
    end for
    return a.ToStr() + "-" + b.ToStr()
end function

function LA_Skip(cat as object) as boolean
    if type(cat.extra) = "roArray"
        for each e in cat.extra
            if type(e) = "roAssociativeArray" and LCase(Str_Of(e.name)) = "skip" then return true
        end for
    end if
    if type(cat.extraSupported) = "roArray"
        for each e in cat.extraSupported
            if LCase(Str_Of(e)) = "skip" then return true
        end for
    end if
    return false
end function

function LA_Group(meta as object, fallback as string) as string
    for each field in ["genre", "genres", "group", "category"]
        v = meta[field]
        if type(v) = "roArray" and v.Count() > 0 then v = v[0]
        name = Str_Of(v).Trim()
        if name <> "" then return name
    end for
    return fallback
end function

function LA_ActiveBases(p as object) as object
    ' Read in the same Task context used by the working Home CatalogTask.
    current = St_Addons()
    if current.Count() > 0 then return current
    if Str_Of(p.pid) = Str_Of(St_ActiveProfile().id) and type(p.addons) = "roArray" then return p.addons
    return []
end function

' -3 = endereco invalido; 200 aqui = resposta que nao era JSON.
function LA_MayReturn(code as integer) as boolean
    return code <> -3 and (code <= 0 or code >= 500)
end function

function LA_NameOf(base as string, hints as dynamic, index as integer) as string
    if type(hints) = "roArray"
        for each h in hints
            if Str_Of(h.base) = base and Str_Of(h.name) <> "" then return Str_Of(h.name)
        end for
    end if
    return "Add-on " + (index + 1).ToStr()
end function

function LA_Load(addons as object, hints as dynamic) as object
    out = []
    errors = []
    seen = {}
    jobs = []
    jobSeen = {}
    diag = { addons: addons.Count(), manifests: 0, catalogs: 0, pages: 0, failures: 0, channels: 0 }
    urls = []
    for each base in addons
        if LA_Http(base) then urls.Push(Addon_Url(base, "/manifest.json"))
    end for
    if urls.Count() = 0 then return { channels: out, errors: errors, diag: diag }
    bases = []
    for each base in addons
        if LA_Http(base) then bases.Push(base)
    end for
    got = Http_FetchHook(urls, 12000, 0, 6, invalid)
    manifests = got.data
    codes = got.codes
    ' Addon que nao respondeu ganha mais uma chance; recusa (401, 403, 429) nao se repete.
    again = []
    spots = []
    for i = 0 to urls.Count() - 1
        code = codes[i]
        if manifests[i] = invalid then print "[Live] addon"; i + 1; " failed code="; code
        if manifests[i] = invalid and LA_MayReturn(code)
            again.Push(urls[i])
            spots.Push(i)
        end if
    end for
    if again.Count() > 0
        got = Http_FetchHook(again, 12000, 0, 3, invalid)
        for i = 0 to spots.Count() - 1
            manifests[spots[i]] = got.data[i]
            codes[spots[i]] = got.codes[i]
            print "[Live] addon"; spots[i] + 1; " retry code="; got.codes[i]
        end for
    end if
    for i = 0 to bases.Count() - 1
        man = manifests[i]
        if type(man) = "roAssociativeArray"
            diag.manifests = diag.manifests + 1
        end if
        if type(man) = "roAssociativeArray" and type(man.catalogs) = "roArray"
            name = Str_Of(man.name).Trim()
            if name = "" then name = "Add-on " + (i + 1).ToStr()
            hash = LA_Digest(bases[i])
            for each cat in man.catalogs
                if type(cat) = "roAssociativeArray"
                    kind = Str_Of(cat["type"])
                    id = Str_Of(cat.id)
                    if LA_IsChannel(LCase(kind)) and id <> "" and jobs.Count() < 64
                        label = Str_Of(cat.name).Trim()
                        if label = "" then label = id
                        jkey = bases[i] + "|" + kind + "|" + id
                        if not jobSeen.DoesExist(jkey)
                            jobSeen[jkey] = true
                            jobs.Push({ base: bases[i], hash: hash, kind: kind, id: id, name: name, label: label, skip: LA_Skip(cat), offset: 0 })
                        end if
                    end if
                end if
            end for
        else if man = invalid
            ' Never display the manifest URL; it can contain private credentials.
            diag.failures = diag.failures + 1
            ' Falha passageira: avisa, e a lista guardada e refeita na proxima abertura.
            ' Endereco recusado, apagado ou invalido nao volta sozinho; nao avisa nem baixa tudo toda vez.
            if LA_MayReturn(codes[i])
                errors.Push(LA_NameOf(bases[i], hints, i))
                diag.partial = true
            end if
        end if
    end for
    ' Reuse catalogs already discovered by Home, only for current profile bases.
    if type(hints) = "roArray"
        for each h in hints
            base = Str_Of(h.base)
            kind = Str_Of(h.kind)
            id = Str_Of(h.id)
            if LA_IsChannel(LCase(kind)) and id <> "" and jobs.Count() < 64
                for each allowed in bases
                    if allowed = base
                        jkey = base + "|" + kind + "|" + id
                        if not jobSeen.DoesExist(jkey)
                            jobSeen[jkey] = true
                            jobs.Push({ base: base, hash: LA_Digest(base), kind: kind, id: id, name: Str_Of(h.name), label: Str_Of(h.label), skip: Bool_Of(h.skip, false), offset: 0 })
                        end if
                        exit for
                    end if
                end for
            end if
        end for
    end if
    ' Catalogo adulto nem chega a ser baixado.
    rules = Adult_Rules()
    clean = []
    for each job in jobs
        if not Adult_Is(rules, job.label) and not Adult_Is(rules, job.id) then clean.Push(job)
    end for
    jobs = clean
    diag.catalogs = jobs.Count()
    for page = 0 to 34
        if jobs.Count() = 0 or out.Count() >= 3500 then exit for
        urls = []
        for each job in jobs
            path = "/catalog/" + job.kind.EncodeUriComponent() + "/" + job.id.EncodeUriComponent()
            if job.offset > 0 then path = path + "/skip=" + job.offset.ToStr()
            urls.Push(Addon_Url(job.base, path + ".json"))
        end for
        data = Http_FetchHook(urls, 12000, 0, 6, invalid).data
        nextJobs = []
        for i = 0 to jobs.Count() - 1
            job = jobs[i]
            j = data[i]
            if type(j) = "roAssociativeArray" and type(j.metas) = "roArray"
                diag.pages = diag.pages + 1
                added = 0
                for each meta in j.metas
                    if out.Count() >= 3500 then exit for
                    if type(meta) = "roAssociativeArray"
                        id = Str_Of(meta.id)
                        name = Str_Of(meta.name).Trim()
                        kind = Str_Of(meta["type"])
                        if kind = "" then kind = job.kind
                        if id <> "" and name <> "" and LA_IsChannel(LCase(kind))
                            key = "addon:" + job.hash + ":" + kind + ":" + id
                            if not seen.DoesExist(key)
                                seen[key] = true
                                logo = Str_Of(meta.logo)
                                if logo = "" then logo = Str_Of(meta.poster)
                                eid = Str_Of(meta.tvgId)
                                if eid = "" then eid = Str_Of(meta.epgId)
                                out.Push({ k: key, n: name, l: logo, g: LA_Group(meta, job.label) + " · " + job.name, e: eid, t: "", s: "addon:" + job.hash, u: "", addonBase: job.base, addonKind: kind, addonId: id, addonName: job.name })
                                added = added + 1
                            end if
                        end if
                    end if
                end for
                ' Stop if a provider ignores skip and repeats the same page.
                if added > 0 and (job.skip or j.metas.Count() >= 100)
                    job.offset = job.offset + j.metas.Count()
                    nextJobs.Push(job)
                end if
            else
                diag.failures = diag.failures + 1
                diag.partial = true
                if job.offset = 0 then errors.Push(job.name)
            end if
        end for
        jobs = nextJobs
    end for
    diag.channels = out.Count()
    return { channels: out, errors: errors, diag: diag }
end function

function LA_Resolve(p as object) as object
    out = []
    base = Str_Of(p.base)
    kind = Str_Of(p.kind)
    id = Str_Of(p.id)
    if not LA_Http(base) or not LA_IsChannel(LCase(kind)) or id = "" then return out
    j = Http_FetchJson(Addon_ResourceUrl(base, "stream", kind, id), 15000)
    if type(j) <> "roAssociativeArray" or type(j.streams) <> "roArray" then return out
    for each s in j.streams
        if type(s) = "roAssociativeArray"
            url = Str_Of(s.url).Trim()
            if LA_Http(url)
                heads = []
                hints = s.behaviorHints
                if type(hints) = "roAssociativeArray" and type(hints.proxyHeaders) = "roAssociativeArray"
                    req = hints.proxyHeaders.request
                    if type(req) = "roAssociativeArray"
                        for each k in req
                            v = Str_Of(req[k])
                            if v <> "" and Instr(1, k + v, Chr(10)) = 0 and Instr(1, k + v, Chr(13)) = 0 then heads.Push(k + ": " + v)
                        end for
                    end if
                end if
                out.Push({ u: url, n: Str_Of(s.name), headers: heads })
                if out.Count() >= 20 then exit for
            end if
        end if
    end for
    return out
end function
