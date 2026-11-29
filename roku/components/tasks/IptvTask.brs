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
        if Bool_Of(p.includeAddons, false)
            addons = LA_ActiveBases(p)
            live = LA_Load(addons, p.hints)
            for each c in live.channels
                r.channels.Push(c)
            end for
            for each err in live.errors
                r.errors.Push(err)
            end for
            r.liveDiag = live.diag
            print "LIVE T02 addons="; live.diag.addons; " manifests="; live.diag.manifests; " catalogs="; live.diag.catalogs; " pages="; live.diag.pages; " failures="; live.diag.failures; " channels="; live.diag.channels
        end if
        m.top.channels = r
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
