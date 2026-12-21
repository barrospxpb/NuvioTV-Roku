sub init()
    m.top.functionName = "execute"
end sub

sub execute()
    mode = m.top.mode
    p = m.top.params
    if p = invalid then p = {}
    if mode = "load"
        force = Bool_Of(p.force, false)
        actualPid = Str_Of(St_ActiveProfile().id)
        if Str_Of(p.pid) <> "" and actualPid <> Str_Of(p.pid)
            m.top.channels = { channels: [], errors: [], epgs: [], liveDiag: { profileMismatch: true } }
            m.top.result = { mode: "epg", ok: false, count: 0 }
            return
        end if
        r = Iptv_Load(force)
        own = r.channels
        clock = CreateObject("roTimespan")
        if Bool_Of(p.includeAddons, false)
            addons = LA_ActiveBases(p)
            saved = invalid
            if not force then saved = LC_Read(addons)
            stale = true
            if saved <> invalid
                stale = saved.age > 10800
                r.liveDiag = { saved: true }
                r = LC_Pack(r, own, saved.channels, { refreshing: stale })
                m.top.channels = r
                print "[Live] saved list shown ms="; clock.TotalMilliseconds(); " age="; saved.age; " refresh="; stale
            end if
            if stale
                live = LA_Load(addons, p.hints)
                print "LIVE T02 addons="; live.diag.addons; " manifests="; live.diag.manifests; " catalogs="; live.diag.catalogs; " pages="; live.diag.pages; " failures="; live.diag.failures; " channels="; live.diag.channels
                ' Se a atualizacao veio pela metade, fica com a lista guardada (por ate um dia).
                good = true
                if saved <> invalid and (live.channels.Count() = 0 or (saved.age < 86400 and live.channels.Count() < saved.channels.Count() * 0.8)) then good = false
                if good
                    LC_Write(addons, live.channels, not Bool_Of(live.diag.partial, false))
                    for each err in live.errors
                        r.errors.Push(err)
                    end for
                    r.liveDiag = live.diag
                    r = LC_Pack(r, own, live.channels, { refresh: saved <> invalid })
                    m.top.channels = r
                end if
                print "[Live] download finished ms="; clock.TotalMilliseconds(); " used="; good
            end if
        else
            r = LC_Pack(r, own, [], {})
            m.top.channels = r
        end if
        wanted = {}
        for each c in r.channels
            e = Str_Of(c.e)
            if e = "" then e = Str_Of(c.n)
            if e <> "" then wanted[LCase(e)] = true
        end for
        epgs = r.epgs
        if type(epgs) <> "roArray" then epgs = []
        if epgs.Count() = 0
            m.top.result = { mode: "epg", ok: true, count: 0, none: true }
            return
        end if
        res = Iptv_Epg(force or Bool_Of(p.forceEpg, false), epgs, wanted)
        res.mode = "epg"
        m.top.result = res
    else if mode = "addonStream"
        alts = []
        if Str_Of(p.pid) = Str_Of(St_ActiveProfile().id)
            for each base in LA_ActiveBases(p)
                if base = Str_Of(p.base)
                    alts = LA_Resolve(p)
                    exit for
                end if
            end for
        end if
        m.top.result = { mode: "addonStream", alts: alts }
    else if mode = "guide"
        ids = p.ids
        if type(ids) <> "roArray" then ids = []
        m.top.result = { mode: "guide", ok: true, guide: Iptv_Guide(ids, ToInt(p.shift, 0)), token: Str_Of(p.token) }
    else if mode = "art"
        titles = p.titles
        if type(titles) <> "roArray" then titles = []
        m.top.result = { mode: "art", art: Iptv_Art(titles) }
    end if
end sub
