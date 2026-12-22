sub init()
    m.top.functionName = "execute"
end sub

sub execute()
    if m.top.folder <> invalid and type(m.top.folder.sources) = "roArray"
        Folder_Execute()
        return
    end if
    addons = St_Addons()
    prefs = St_Prefs()
    serverLimit = ToInt(prefs.rowSize, 20)
    prefs.rowSize = 12
    m.prefs = prefs
    m.cachePath = "cachefs:/home_" + St_ActiveProfile().id + ".json"
    cache = Home_ReadCache(addons)
    cachedManifests = {}
    if cache <> invalid
        for each entry in cache.manifests
            if type(entry) = "roAssociativeArray" then cachedManifests[Str_Of(entry.base)] = entry
        end for
        m.top.addonCount = addons.Count()
        m.top.failed = 0
        m.top.manifests = cache.manifests
        m.top.catalogs = cache.catalogs
        m.top.early = Home_Build(cache.rows, prefs, true)
    end if

    manifestUrls = []
    for each base in addons
        manifestUrls.Push(Addon_Url(base, "/manifest.json"))
    end for
    raw = Http_FetchHook(manifestUrls, 15000, 0, 8, invalid).data

    manifests = []
    failed = 0
    for i = 0 to addons.Count() - 1
        man = raw[i]
        if type(man) = "roAssociativeArray"
            manifests.Push({
                base: addons[i]
                name: Addon_Name(man, addons[i])
                manifest: {
                    id: Str_Of(man.id)
                    name: Str_Of(man.name)
                    resources: man.resources
                    types: man.types
                    idPrefixes: man.idPrefixes
                }
                catalogs: Home_SlimCatalogs(man.catalogs)
                search: Addon_SearchCatalogs(man)
            })
        else if cachedManifests.DoesExist(addons[i])
            manifests.Push(cachedManifests[addons[i]])
        else
            failed = failed + 1
        end if
    end for

    all = []
    seen = {}
    for each entry in manifests
        if type(entry.catalogs) = "roArray"
            for each cat in entry.catalogs
                if type(cat) = "roAssociativeArray" and IsStr(cat["type"]) and IsStr(cat.id) and Disc_Usable(cat)
                    key = St_CatalogKey(entry.manifest, entry.base, cat)
                    if seen.DoesExist(key) then key = key + "|" + all.Count().ToStr()
                    seen[key] = true
                    name = Str_Of(cat.name).Trim()
                    if name = "" then name = cat.id
                    all.Push({
                        key: key
                        name: name
                        kind: cat["type"]
                        id: cat.id
                        addon: entry.name
                        base: entry.base
                        hidden: prefs.hidden.DoesExist(key)
                        status: ""
                        count: 0
                        genres: Disc_Genres(cat)
                        skip: Disc_Skip(cat)
                        filter: Disc_Filter(cat)
                        needsExtra: Addon_RequiresExtra(cat)
                    })
                end if
            end for
        end if
    end for

    ordered = St_ApplyOrder(all, prefs.order)
    visible = []
    urls = []
    for each c in ordered
        if not c.hidden and not Bool_Of(c.needsExtra, false) and not Home_IsLive(c.kind)
            visible.Push(c)
            urls.Push(Addon_ResourceUrl(c.base, "catalog", c.kind, c.id))
        end if
    end for
    slim = []
    for each entry in manifests
        copy = {}
        copy.Append(entry)
        copy.Delete("catalogs")
        slim.Push(copy)
    end for
    m.top.addonCount = addons.Count()
    m.top.failed = failed
    m.top.catalogs = ordered
    m.top.manifests = slim
    m.visible = visible
    m.rowData = []
    m.shownPrefix = 0
    m.progressive = cache = invalid
    m.skip = {}
    m.namesLater = []
    m.clock = CreateObject("roTimespan")
    m.lastShown = 0
    m.pattern = Poster_Pattern("home")
    for i = 0 to visible.Count() - 1
        m.rowData.Push(invalid)
    end for
    hook = Home_OnResult
    fetched = Http_FetchHook(urls, 30000, prefs.rowSize, 10, hook)
    for i = 0 to visible.Count() - 1
        if m.rowData[i] = invalid then Home_OnResult(i, fetched.data, fetched.diag)
    end for
    if m.namesLater.Count() > 0
        Names_Translate(m.namesLater, true)
        for each f in m.namesLater
            f.ref.title = f.title
        end for
    end if

    Progress_Enrich(manifests)
    saved = {}
    if cache <> invalid
        for each r in cache.rows
            if type(r) = "roAssociativeArray" and type(r.items) = "roArray" and r.items.Count() > 0 then saved[Str_Of(r.key)] = r
        end for
    end if
    rows = []
    for i = 0 to visible.Count() - 1
        r = m.rowData[i]
        if type(r) = "roAssociativeArray" and r.items.Count() > 0
            rows.Push(r)
        else if saved.DoesExist(visible[i].key)
            rows.Push(saved[visible[i].key])
        end if
    end for
    srv = Srv_HomeRows(serverLimit)
    if srv.Count() > 0
        srv.Append(rows)
        rows = srv
    end if
    root = Home_Build(rows, prefs, true)

    Home_WriteCache(addons, manifests, ordered, rows)
    for each entry in manifests
        if type(entry) = "roAssociativeArray" then entry.Delete("catalogs")
    end for
    m.top.addonCount = addons.Count()
    m.top.failed = failed
    m.top.manifests = manifests
    m.top.catalogs = ordered
    m.top.content = root
end sub

' Build 119: live channels stay on the Live page and never become Home rows.
function Home_IsLive(kind as dynamic) as boolean
    k = LCase(Str_Of(kind))
    return k = "tv" or k = "channel" or k = "channels" or k = "live" or k = "iptv"
end function

function Home_SlimCatalogs(list as dynamic) as dynamic
    if type(list) <> "roArray" then return list
    out = []
    for each cat in list
        if type(cat) = "roAssociativeArray"
            slim = { "type": cat["type"], id: cat.id, name: cat.name }
            if cat.DoesExist("extra") then slim.extra = cat.extra
            if cat.DoesExist("extraRequired") then slim.extraRequired = cat.extraRequired
            if cat.DoesExist("extraSupported") then slim.extraSupported = cat.extraSupported
            if cat.DoesExist("genres") then slim.genres = cat.genres
            out.Push(slim)
        end if
    end for
    return out
end function

sub Names_Items(list as object, net = true as boolean)
    foreign = []
    for each it in list
        if Str_HasForeign(it.title)
            foreign.Push({ id: Str_Of(it.metaId), kind: Str_Of(it.kind), title: it.title, original: it.title, ref: it })
        else
            it.title = Str_Glyphs(it.title)
        end if
    end for
    if foreign.Count() = 0 then return
    Names_Translate(foreign, net)
    cache = Names_Cache()
    for each f in foreign
        f.ref.title = f.title
        if not net and not cache.DoesExist(f.id) then m.namesLater.Push(f)
    end for
end sub

sub Home_OnResult(index as integer, data as object, diag as object)
    if index < 0
        Home_Stall()
        return
    end if
    if m.rowData[index] <> invalid then return
    c = m.visible[index]
    status = diag[index]
    if status = "ok" then status = L("Sin títulos")
    row = { key: c.key, name: c.name, kind: c.kind, shape: "poster", items: [] }
    parsed = data[index]
    if type(parsed) = "roAssociativeArray" and type(parsed.metas) = "roArray" and parsed.metas.Count() > 0
        row.shape = Catalog_Shape(parsed.metas)
        rowPattern = m.pattern
        if row.shape <> "poster" then rowPattern = ""
        for each meta in parsed.metas
            if row.items.Count() >= m.prefs.rowSize then exit for
            if type(meta) = "roAssociativeArray" and IsStr(meta.id) then row.items.Push(Catalog_ItemData(meta, c.kind, rowPattern))
        end for
        if row.items.Count() > 0 then status = "ok"
        Names_Items(row.items, false)
    end if
    c.status = status
    c.count = row.items.Count()
    m.rowData[index] = row
    data[index] = invalid
    Home_Early(false)
end sub

sub Home_Stall()
    if not m.progressive then return
    if m.clock.TotalMilliseconds() < 4000 then return
    if m.clock.TotalMilliseconds() - m.lastShown < 2500 then return
    Home_Early(true)
end sub

sub Home_Early(stalled as boolean)
    if not m.progressive then return
    prefix = m.shownPrefix
    while prefix < m.rowData.Count() and (m.rowData[prefix] <> invalid or m.skip.DoesExist(prefix.ToStr()))
        prefix = prefix + 1
    end while
    if stalled and prefix < m.rowData.Count()
        ready = 0
        for i = prefix to m.rowData.Count() - 1
            if m.rowData[i] <> invalid then ready = ready + 1
        end for
        if ready = 0 then return
        while prefix < m.rowData.Count()
            if m.rowData[prefix] = invalid then m.skip[prefix.ToStr()] = true
            prefix = prefix + 1
        end while
    end if
    if prefix = m.shownPrefix then return
    rows = []
    for i = 0 to prefix - 1
        r = m.rowData[i]
        if r <> invalid and r.items.Count() > 0 then rows.Push(r)
    end for
    if not stalled and rows.Count() < 2 and prefix < m.rowData.Count() and m.clock.TotalMilliseconds() < 4000 then return
    if rows.Count() = 0 then return
    m.shownPrefix = prefix
    m.lastShown = m.clock.TotalMilliseconds()
    m.top.early = Home_Build(rows, m.prefs, true)
end sub

' Build 123: clean Home row titles. Emoji are removed by their UTF-8 bytes, because the
' character codes Roku reports for them are not reliable. Flags stay for Str_Glyphs.
' Build 124: the Christmas tree is drawn by InterDisplay-Bold in place of U+00A4
' (ferramentas/arvore-na-fonte.js). Returns the bytes the tree emoji takes at i, or 0.
function Home_TreeSize(src as object, i as integer) as integer
    n = src.Count()
    if i + 4 <= n and src[i] = 240 and src[i + 1] = 159
        if src[i + 2] = 142 and src[i + 3] = 132 then return 4
        if src[i + 2] = 140 and src[i + 3] = 178 then return 4
    end if
    ' The same emoji when the JSON parser leaves it as two separate halves.
    if i + 6 <= n and src[i] = 237 and src[i + 1] = 160 and src[i + 2] = 188 and src[i + 3] = 237
        if src[i + 4] = 190 and src[i + 5] = 132 then return 6
        if src[i + 4] = 188 and src[i + 5] = 178 then return 6
    end if
    return 0
end function

function Home_CleanTitle(text as string) as string
    text = CreateObject("roRegex", ":(christmas_tree|evergreen_tree):", "i").ReplaceAll(text, Chr(164))
    text = CreateObject("roRegex", ":[a-z0-9_+\-]{2,}:", "i").ReplaceAll(text, " ")
    src = CreateObject("roByteArray")
    src.FromAsciiString(text)
    out = CreateObject("roByteArray")
    n = src.Count()
    i = 0
    while i < n
        b = src[i]
        size = 1
        if b >= 240
            size = 4
        else if b >= 224
            size = 3
        else if b >= 192
            size = 2
        end if
        keep = i + size <= n
        tree = Home_TreeSize(src, i)
        if tree > 0
            size = tree
            keep = false
            out.Push(194)
            out.Push(164)
        end if
        if keep and size = 4
            keep = b = 240 and src[i + 1] = 159 and src[i + 2] = 135
        else if keep and size = 3
            ' Symbols and dingbats, joiners, variation selectors and split surrogates.
            if b = 226 and src[i + 1] >= 134 then keep = false
            if b = 226 and src[i + 1] = 128 and src[i + 2] >= 139 and src[i + 2] <= 143 then keep = false
            if b = 239 and src[i + 1] = 184 and src[i + 2] <= 143 then keep = false
            if b = 237 and src[i + 1] >= 160 then keep = false
        end if
        if keep
            for j = i to i + size - 1
                out.Push(src[j])
            end for
        end if
        i = i + size
    end while
    text = Str_Glyphs(out.ToAsciiString())
    return CreateObject("roRegex", "\s{2,}", "").ReplaceAll(text, " ").Trim()
end function

function Home_Build(rows as object, prefs as object, withCollections as boolean) as object
    root = CreateObject("roSGNode", "ContentNode")
    for each cw in Content_ContinueRows()
        root.appendChild(cw)
    end for
    hidden = prefs.hidden
    if type(hidden) <> "roAssociativeArray" then hidden = {}
    today = ""
    if Bool_Of(St_Pref("hideUnreleased"), false) then today = Left(CreateObject("roDateTime").ToISOString(), 10)
    catsByKey = {}
    cats = m.top.catalogs
    if type(cats) = "roArray"
        for each c in cats
            catsByKey[Str_Of(c.key)] = c
        end for
    end if
    ' The type (Movies, Series) is added only when two rows would have the same name.
    sameName = {}
    for each r in rows
        if type(r) = "roAssociativeArray" and type(r.items) = "roArray" and r.items.Count() > 0 and not hidden.DoesExist(Str_Of(r.key)) and not Home_IsLive(r.kind)
            nameKey = LCase(Home_CleanTitle(Str_Of(r.name)))
            sameName[nameKey] = ToInt(sameName[nameKey], 0) + 1
        end if
    end for
    for each r in rows
        if type(r) = "roAssociativeArray" and type(r.items) = "roArray" and r.items.Count() > 0 and not hidden.DoesExist(Str_Of(r.key)) and not Home_IsLive(r.kind)
            row = root.createChild("ContentNode")
            rowName = Home_CleanTitle(Str_Of(r.name))
            if rowName = ""
                rowName = TypePlural(Str_Of(r.kind))
            else if ToInt(sameName[LCase(rowName)], 0) > 1
                rowName = rowName + "  ·  " + TypePlural(Str_Of(r.kind))
            end if
            row.title = rowName
            if type(prefs.titles) = "roAssociativeArray" and IsStr(prefs.titles[r.key]) then row.title = Home_CleanTitle(prefs.titles[r.key])
            row.addFields({ key: Str_Of(r.key), shape: Str_Of(r.shape) })
            cat = catsByKey[Str_Of(r.key)]
            topTen = Home_IsTopTen(row.title) or Home_IsTopTen(Str_Of(r.name))
            cap = r.items.Count()
            if cat <> invalid then cap = 12
            if topTen then cap = 10
            for each item in r.items
                if row.getChildCount() >= cap then exit for
                if today = "" or not Item_Unreleased(item, today) then Content_Item(row, item)
            end for
            if row.getChildCount() = 0
                root.removeChild(row)
            else if cat <> invalid and not topTen
                if r.items.Count() >= cap or Bool_Of(cat.skip, false)
                    tile = row.createChild("ContentNode")
                    tile.title = L("Ver todo")
                    tile.addFields({ itemType: "seeall", gridKey: Str_Of(r.key), metaId: "", idx: row.getChildCount() - 1, arts: Home_StackArts(row, r.items, cap) })
                end if
            end if
        end if
    end for
    if withCollections
        Collections_Rows(root, prefs)
    else
        Rows_Sort(root, prefs.order)
    end if
    return root
end function

' Posteres do cartao "Ver tudo": de preferencia os proximos da lista, que a fileira ainda nao mostra.
function Home_StackArts(row as object, items as object, cap as integer) as object
    out = []
    spare = CreateObject("roSGNode", "ContentNode")
    for i = cap to items.Count() - 1
        if spare.getChildCount() >= 3 then exit for
        Content_Item(spare, items[i])
    end for
    for each source in [spare, row]
        for i = 0 to source.getChildCount() - 1
            url = source.getChild(i).HDPosterUrl
            if out.Count() < 3 and url <> "" then out.Push(url)
        end for
    end for
    return out
end function

function Home_Signature(addons as object) as string
    return addons.Join("|") + "#" + ToInt(St_Prefs().rowSize, 0).ToStr() + "#" + Str_Of(St_Pref("customPoster"))
end function

function Home_ReadCache(addons as object) as dynamic
    if addons.Count() = 0 then return invalid
    fs = CreateObject("roFileSystem")
    if fs = invalid then return invalid
    if not fs.Exists(m.cachePath) then return invalid
    text = ReadAsciiFile(m.cachePath)
    if text = "" then return invalid
    cache = ParseJson(text)
    if type(cache) <> "roAssociativeArray" then return invalid
    if Str_Of(cache.sig) <> Home_Signature(addons) then return invalid
    if type(cache.rows) <> "roArray" or cache.rows.Count() = 0 then return invalid
    if type(cache.manifests) <> "roArray" then return invalid
    if type(cache.catalogs) <> "roArray" then cache.catalogs = []
    return cache
end function

sub Home_WriteCache(addons as object, manifests as object, catalogs as object, rows as object)
    if rows.Count() = 0 then return
    full = []
    for each entry in manifests
        copy = {}
        copy.Append(entry)
        full.Push(copy)
    end for
    WriteAsciiFile(m.cachePath, FormatJson({ sig: Home_Signature(addons), manifests: full, catalogs: catalogs, rows: rows }))
end sub

sub Progress_Enrich(manifests as object)
    list = St_Progress()
    jobs = []
    urls = []
    for i = 0 to list.Count() - 1
        e = list[i]
        if Str_Of(e.poster) = "" or Str_Of(e.title) = ""
            kind = Str_Of(e.kind)
            if kind = "" then kind = "movie"
            url = ""
            for each entry in manifests
                if url = "" and Addon_Supports(entry.manifest, "meta", kind, e.metaId) then url = Addon_ResourceUrl(entry.base, "meta", kind, e.metaId)
            end for
            if url = "" and Left(e.metaId, 2) = "tt" then url = Addon_ResourceUrl("https://v3-cinemeta.strem.io", "meta", kind, e.metaId)
            if url <> ""
                jobs.Push(i)
                urls.Push(url)
            end if
        end if
    end for
    if urls.Count() = 0 then return
    results = Http_FetchJsonAll(urls, 12000)
    changed = false
    for j = 0 to jobs.Count() - 1
        data = results[j]
        if type(data) = "roAssociativeArray" and type(data.meta) = "roAssociativeArray"
            e = list[jobs[j]]
            meta = data.meta
            if Str_Of(e.title) = "" then e.title = Str_Of(meta.name)
            if Str_Of(e.poster) = "" then e.poster = Str_Of(meta.poster)
            if Str_Of(e.background) = "" then e.background = Str_Of(meta.background)
            changed = true
        end if
    end for
    if changed then St_Set(St_ProgressKey(), list)
end sub

function Catalog_Shape(metas as object) as string
    counts = { poster: 0, landscape: 0, square: 0 }
    checked = 0
    for each meta in metas
        if checked >= 10 then exit for
        if type(meta) = "roAssociativeArray"
            shape = LCase(Str_Of(meta.posterShape))
            if shape = "regular" or shape = "" then shape = "poster"
            if counts.DoesExist(shape) then counts[shape] = counts[shape] + 1
            checked = checked + 1
        end if
    end for
    best = "poster"
    if counts.landscape > counts[best] then best = "landscape"
    if counts.square > counts[best] then best = "square"
    return best
end function

sub Collections_Rows(root as object, prefs as object)
    cols = St_ReadFile("collections_" + St_ActiveProfile().id)
    if type(cols) <> "roArray"
        print "[Diag Home] collections file missing"
        return
    end if
    if cols.Count() = 0 then return
    hidden = prefs.hidden
    if type(hidden) <> "roAssociativeArray" then hidden = {}
    for each col in cols
        if type(col) = "roAssociativeArray" and type(col.folders) = "roArray" and col.folders.Count() > 0
            key = "col:" + Str_Of(col.id)
            if not hidden.DoesExist(key)
                row = root.createChild("ContentNode")
                row.title = Str_Glyphs(Str_Of(col.title)).Trim()
                shape = "square"
                first = col.folders[0]
                if type(first) = "roAssociativeArray" and Str_Of(first.shape) <> "" then shape = first.shape
                row.addFields({ key: key, shape: shape, pinned: Bool_Of(col.pin, false) })
                for each folder in col.folders
                    if type(folder) = "roAssociativeArray"
                        cover = Img_Fix(Str_Of(folder.cover))
                        if cover = "" then cover = Img_Fix(Str_Of(col.backdrop))
                        item = Content_Item(row, {
                            title: Str_Glyphs(Str_Of(folder.title)).Trim()
                            poster: cover
                            logo: Img_Fix(Str_Of(folder.logo))
                            description: ""
                            kind: "folder"
                            metaId: "folder:" + Str_Of(col.id) + ":" + Str_Of(folder.id)
                            videoId: ""
                            background: Img_Fix(Folder_Back(folder))
                            metaLine: Str_Of(col.title)
                            episodeLabel: ""
                            progress: 0.0
                        })
                        item.addFields({ gif: Img_Fix(Str_Of(folder.gif)), heroVideo: Str_Of(folder.video), colTitle: Str_Glyphs(Str_Of(col.title)).Trim(), hideTitle: Bool_Of(folder.hideTitle, false), folder: { title: Str_Of(folder.title), sources: folder.sources, backdrop: Str_Of(folder.backdrop) } })
                    end if
                end for
            end if
        end if
    end for
    Rows_Sort(root, prefs.order)
end sub

sub Rows_Sort(root as object, order as dynamic)
    rank = {}
    if type(order) = "roArray"
        for i = 0 to order.Count() - 1
            if IsStr(order[i]) then rank[order[i]] = i
        end for
    end if
    entries = []
    for i = 0 to root.getChildCount() - 1
        row = root.getChild(i)
        r = 100000 + i
        if row.id = "cw"
            r = -2
        else if row.hasField("pinned") and row.pinned
            r = -1
        else if row.hasField("key") and rank.DoesExist(row.key)
            r = rank[row.key]
        end if
        entries.Push({ row: row, r: r })
    end for
    sorted = []
    while entries.Count() > 0
        best = 0
        for j = 1 to entries.Count() - 1
            if entries[j].r < entries[best].r then best = j
        end for
        sorted.Push(entries[best].row)
        entries.Delete(best)
    end while
    root.removeChildrenIndex(root.getChildCount(), 0)
    root.appendChildren(sorted)
end sub

function Folder_GridCols(shape as string) as integer
    if shape = "landscape" then return 3
    if shape = "square" then return 4
    return 5
end function

sub Folder_Execute()
    f = m.top.folder
    grid = Bool_Of(f.grid, false)
    manifests = m.top.baseManifests
    if manifests = invalid then manifests = []
    prefs = St_Prefs()
    urls = []
    infos = []
    integ = St_Integrations()
    tmdbKey = Key_Tmdb(integ)
    lang = Tmdb_Lang()
    for each src in f.sources
        if type(src) = "roAssociativeArray"
            provider = LCase(Str_Of(src.provider))
            print "[Folder] source provider="; provider; " type="; Str_Of(src["type"]); Str_Of(src.mediaType); " catalog="; Str_Of(src.catalogId); " genre="; Str_Of(src.genre); " tmdb="; Str_Of(src.tmdbSourceType); " key="; tmdbKey <> ""
            if provider = "" or provider = "addon"
                base = St_NormalizeUrl(Str_Of(src.base))
                if base = ""
                    for each entry in manifests
                        if base = "" and entry.manifest <> invalid and entry.manifest.id = Str_Of(src.addonId) then base = entry.base
                    end for
                end if
                if base = "" then Folder_Fail(L("Addon no instalado: ") + Str_Of(src.addonId), -1)
                if base <> "" and Str_Of(src["type"]) <> "" and Str_Of(src.catalogId) <> ""
                    kinds = Folder_Kinds(Str_Of(src["type"]), Str_Of(src.catalogId))
                    path = "/" + Str_Of(src.catalogId).EncodeUriComponent()
                    extras = []
                    genre = Str_Of(src.genre)
                    filter = Str_Of(src.filter)
                    if filter = "" then filter = "genre"
                    if genre <> "" then extras.Push(filter.EncodeUriComponent() + "=" + genre.EncodeUriComponent())
                    if ToInt(f.pageSkip, 0) > 0 then extras.Push("skip=" + ToInt(f.pageSkip, 0).ToStr())
                    if extras.Count() > 0 then path = path + "/" + extras.Join("&")
                    tries = []
                    for each k in kinds
                        tries.Push({ kind: k, url: Addon_Url(base, "/catalog/" + k.EncodeUriComponent() + path + ".json") })
                    end for
                    urls.Push(tries[0].url)
                    title = Str_Of(src.title)
                    if title = "" then title = TypePlural(src["type"])
                    infos.Push({ title: title, kind: tries[0].kind, provider: "addon", tries: tries })
                end if
            else if provider = "tmdb" and tmdbKey <> ""
                if UCase(Str_Of(src.tmdbSourceType)) = "PERSON" and Str_Any(src.tmdbId) = "" and Str_Of(src.personName) <> ""
                    found = Http_Request("GET", "https://api.themoviedb.org/3/search/person?api_key=" + tmdbKey + "&language=" + lang + "&query=" + Str_Of(src.personName).EncodeUriComponent(), {}, invalid, 10000).json
                    if type(found) = "roAssociativeArray" and type(found.results) = "roArray" and found.results.Count() > 0 then src.tmdbId = Str_Any(found.results[0].id)
                end if
                job = Folder_TmdbUrl(src, tmdbKey, lang)
                if job <> invalid
                    job.onlyKind = Str_Of(src.onlyKind)
                    urls.Push(job.url)
                    infos.Push(job)
                end if
            else if provider = "tmdb"
                ' Sem chave do TMDB a fonte nao carrega: avisa em vez de mostrar a pasta vazia.
                Folder_Fail(L("Clave de TMDB") + ": " + L("Falta"), -1)
            else if provider = "trakt"
                req = Folder_TraktRequest(src, "")
                if req = invalid
                    Folder_Fail("Trakt", 0)
                else
                    infos.Push({ title: Str_Of(src.title), provider: "trakt", src: src })
                    urls.Push(req)
                end if
            else if provider = "mdblist" and Mdb_Ready(integ)
                infos.Push({ title: Str_Of(src.title), provider: "mdblist", src: src })
                urls.Push("")
            else if provider = "mdblist"
                Folder_Fail("MDBList", -1)
            end if
        end if
    end for
    root = CreateObject("roSGNode", "ContentNode")
    if urls.Count() > 0
        direct = []
        index = []
        for i = 0 to urls.Count() - 1
            if type(urls[i]) = "roAssociativeArray" or urls[i] <> ""
                direct.Push(urls[i])
                index.Push(i)
            end if
        end for
        results = []
        codes = []
        for i = 0 to urls.Count() - 1
            results.Push(invalid)
            codes.Push(0)
        end for
        if direct.Count() > 0
            fetched = Http_FetchHook(direct, 30000, 0, 8, invalid)
            for j = 0 to index.Count() - 1
                results[index[j]] = fetched.data[j]
                codes[index[j]] = fetched.codes[j]
            end for
        end if
        Folder_Retry(infos, results, codes)
        for i = 0 to infos.Count() - 1
            info = infos[i]
            metas = invalid
            if info.provider = "addon"
                data = results[i]
                if type(data) = "roAssociativeArray" and type(data.metas) = "roArray"
                    metas = data.metas
                    if grid and f.sources.Count() = 1 then m.top.folderCount = metas.Count()
                else if codes[i] <> 200
                    Folder_Fail(Str_Of(info.title), codes[i])
                end if
            else if info.provider = "tmdb"
                metas = Folder_TmdbMetas(results[i], info)
                if type(results[i]) <> "roAssociativeArray" then Folder_Fail("TMDB", 0)
            else if info.provider = "trakt"
                metas = Folder_TraktMetas(info.src, results[i], codes[i])
            else if info.provider = "mdblist"
                metas = Folder_MdbMetas(info.src, integ)
            end if
            found = 0
            if type(metas) = "roArray" then found = metas.Count()
            print "[Folder] result "; i; " provider="; info.provider; " type="; Str_Of(info.kind); " code="; codes[i]; " items="; found
            groups = [{ title: Str_Of(info.title), metas: metas }]
            if (Str_Of(info.mode) = "person" or Str_Of(info.mode) = "director") and type(metas) = "roArray"
                movies = []
                shows = []
                for each mt in metas
                    if mt["type"] = "series" then shows.Push(mt) else movies.Push(mt)
                end for
                groups = [{ title: L("Películas"), metas: movies }, { title: L("Series"), metas: shows }]
                if Str_Of(info.onlyKind) = "movie" then groups = [groups[0]]
                if Str_Of(info.onlyKind) = "series" then groups = [groups[1]]
            end if
            for each grp in groups
                metas = grp.metas
                info.title = grp.title
                if type(metas) = "roArray" and metas.Count() > 0
                    title = Str_Glyphs(Str_Of(info.title)).Trim()
                    shape = Catalog_Shape(metas)
                    limit = prefs.rowSize
                    if grid then limit = metas.Count()
                    batch = []
                    for each meta in metas
                        if batch.Count() >= limit then exit for
                        if type(meta) = "roAssociativeArray" and IsStr(meta.id)
                            kind = Str_Of(info.kind)
                            if kind = "" then kind = Str_Of(meta["type"])
                            batch.Push(Catalog_ItemData(meta, kind, ""))
                        end if
                    end for
                    Names_Items(batch)
                    cols = batch.Count()
                    if grid then cols = Folder_GridCols(shape)
                    row = invalid
                    part = 0
                    for k = 0 to batch.Count() - 1
                        if k mod cols = 0
                            row = root.createChild("ContentNode")
                            if part = 0 then row.title = title
                            row.addFields({ shape: shape, key: "all:" + title + "#" + part.ToStr(), gridPart: part })
                            part = part + 1
                        end if
                        Content_Item(row, batch[k])
                    end for
                end if
            end for
        end for
    end if
    if m.folderFails <> invalid then m.top.folderFails = m.folderFails
    m.top.content = root
end sub


' Tipos a pedir ao addon, em ordem. O Tomato (AIOMetadata) deixa trocar o tipo exibido
' ("filmes" no lugar de "movie") e responde lista vazia quando recebe o tipo trocado.
function Folder_Kinds(kind as string, catalogId as string) as object
    low = LCase(kind)
    if low = "movie" or low = "series" or low = "tv" or low = "channel" then return [kind]
    id = LCase(catalogId)
    if Instr(1, id, ".movie.") > 0 or Right(id, 6) = "_movie" then return ["movie", kind]
    if Instr(1, id, ".series.") > 0 or Instr(1, id, ".tv.") > 0 or Right(id, 7) = "_series" then return ["series", kind]
    return [kind, "movie", "series"]
end function

' Fonte de addon que veio vazia: tenta o proximo tipo da lista.
sub Folder_Retry(infos as object, results as object, codes as object)
    for turn = 1 to 2
        urls = []
        index = []
        for i = 0 to infos.Count() - 1
            tries = infos[i].tries
            if type(tries) = "roArray" and turn < tries.Count() and not Folder_HasMetas(results[i])
                urls.Push(tries[turn].url)
                index.Push(i)
            end if
        end for
        if urls.Count() = 0 then return
        fetched = Http_FetchHook(urls, 30000, 0, 8, invalid)
        for j = 0 to index.Count() - 1
            i = index[j]
            found = Folder_HasMetas(fetched.data[j])
            print "[Folder] retry "; i; " type="; infos[i].tries[turn].kind; " code="; fetched.codes[j]; " found="; found
            if found
                results[i] = fetched.data[j]
                codes[i] = fetched.codes[j]
                infos[i].kind = infos[i].tries[turn].kind
            end if
        end for
    end for
end sub

function Folder_HasMetas(data as dynamic) as boolean
    if type(data) <> "roAssociativeArray" then return false
    if type(data.metas) <> "roArray" then return false
    return data.metas.Count() > 0
end function

function Folder_TmdbUrl(src as object, key as string, lang as string) as dynamic
    api = "https://api.themoviedb.org/3"
    kind = UCase(Str_Of(src.tmdbSourceType))
    id = Str_Any(src.tmdbId)
    media = "movie"
    if UCase(Str_Of(src.mediaType)) = "TV" or kind = "NETWORK" then media = "tv"
    title = Str_Of(src.title)
    q = "api_key=" + key + "&language=" + lang
    if kind = "COLLECTION" and id <> "" then return { url: api + "/collection/" + id + "?" + q, provider: "tmdb", kind: "movie", mode: "parts", title: title }
    if kind = "LIST" and id <> "" then return { url: api + "/list/" + id + "?" + q, provider: "tmdb", kind: "", mode: "items", media: media, title: title }
    if (kind = "PERSON" or kind = "DIRECTOR") and id <> "" then return { url: api + "/person/" + id + "/combined_credits?" + q, provider: "tmdb", kind: "", mode: LCase(kind), media: media, title: title }
    sortBy = Str_Of(src.sortBy)
    if sortBy = "" or sortBy = "original"
        sortBy = "popularity.desc"
    end if
    params = [q, "page=1", "sort_by=" + sortBy]
    filters = src.filters
    if type(filters) <> "roAssociativeArray" then filters = {}
    tv = media = "tv"
    pairs = [["withGenres", "with_genres"], ["withoutGenres", "without_genres"], ["voteAverageGte", "vote_average.gte"], ["voteAverageLte", "vote_average.lte"], ["voteCountGte", "vote_count.gte"], ["withOriginalLanguage", "with_original_language"], ["withOriginCountry", "with_origin_country"], ["withKeywords", "with_keywords"], ["withoutKeywords", "without_keywords"], ["withCompanies", "with_companies"], ["withoutCompanies", "without_companies"], ["withoutWatchProviders", "without_watch_providers"]]
    for each pr in pairs
        v = Str_Any(filters[pr[0]])
        if pr[0] = "voteAverageLte" and (v = "0" or v = "0.0") then v = ""
        if v <> "" then params.Push(pr[1] + "=" + v.EncodeUriComponent())
    end for
    gte = Str_Any(filters.releaseDateGte)
    lte = Str_Any(filters.releaseDateLte)
    if tv
        if gte <> "" then params.Push("first_air_date.gte=" + gte)
        if lte <> "" then params.Push("first_air_date.lte=" + lte)
        if Str_Any(filters.withNetworks) <> "" then params.Push("with_networks=" + Str_Any(filters.withNetworks).EncodeUriComponent())
    else
        if gte <> "" then params.Push("primary_release_date.gte=" + gte)
        if lte <> "" then params.Push("primary_release_date.lte=" + lte)
    end if
    year = ToInt(filters.year, 0)
    if year > 0
        if tv then params.Push("first_air_date_year=" + year.ToStr()) else params.Push("year=" + year.ToStr())
    end if
    if Str_Any(filters.withWatchProviders) <> ""
        region = Str_Any(filters.watchRegion)
        if region = "" then region = "US"
        params.Push("watch_region=" + region)
        params.Push("with_watch_providers=" + Str_Any(filters.withWatchProviders).EncodeUriComponent())
        params.Push("with_watch_monetization_types=" + "flatrate|free|ads|rent|buy".EncodeUriComponent())
    end if
    if kind = "COMPANY" and id <> "" then params.Push("with_companies=" + id)
    if kind = "NETWORK" and id <> ""
        params.Push("with_networks=" + id)
        params.Push("with_status=" + "0|3|4".EncodeUriComponent())
    end if
    return { url: api + "/discover/" + media + "?" + params.Join("&"), provider: "tmdb", kind: "", mode: "results", media: media, title: title }
end function

function Folder_TmdbMeta(item as dynamic, media as string) as dynamic
    if type(item) <> "roAssociativeArray" or item.id = invalid then return invalid
    m2 = Str_Of(item.media_type)
    if m2 = "" then m2 = media
    if m2 <> "movie" and m2 <> "tv" then return invalid
    name = Str_Of(item.title)
    if name = "" then name = Str_Of(item.name)
    if name = "" then return invalid
    kind = "movie"
    if m2 = "tv" then kind = "series"
    poster = ""
    if Str_Of(item.poster_path) <> "" then poster = "https://image.tmdb.org/t/p/w342" + item.poster_path
    back = ""
    if Str_Of(item.backdrop_path) <> "" then back = "https://image.tmdb.org/t/p/w1280" + item.backdrop_path
    if poster = "" then poster = back
    date = Str_Of(item.release_date)
    if date = "" then date = Str_Of(item.first_air_date)
    rating = ""
    if item.vote_average <> invalid and item.vote_average > 0 then rating = Str(Int(item.vote_average * 10) / 10).Trim()
    return { id: "tmdb:" + Str_Any(item.id), type: kind, name: name, poster: poster, background: back, description: Str_Of(item.overview), releaseInfo: Left(date, 4), released: date, imdbRating: rating }
end function

function Folder_TmdbMetas(data as dynamic, info as object) as object
    out = []
    if type(data) <> "roAssociativeArray" then return out
    list = invalid
    media = Str_Of(info.media)
    if info.mode = "parts"
        list = data.parts
        media = "movie"
    else if info.mode = "items"
        list = data.items
    else if info.mode = "person"
        list = data.cast
    else if info.mode = "director"
        crew = []
        if type(data.crew) = "roArray"
            for each c in data.crew
                if type(c) = "roAssociativeArray" and LCase(Str_Of(c.job)) = "director" then crew.Push(c)
            end for
        end if
        list = crew
    else
        list = data.results
    end if
    if type(list) <> "roArray" then return out
    if Str_Of(info.mode) = "person" or Str_Of(info.mode) = "director" then list = Folder_ByVotes(list)
    seen = {}
    for each item in list
        meta = Folder_TmdbMeta(item, media)
        if meta <> invalid and not seen.DoesExist(meta.id)
            seen[meta.id] = true
            out.Push(meta)
        end if
    end for
    return out
end function

function Folder_ByVotes(list as object) as object
    pool = []
    for each item in list
        if type(item) = "roAssociativeArray" then pool.Push(item)
    end for
    out = []
    while pool.Count() > 0 and out.Count() < 60
        best = 0
        for i = 1 to pool.Count() - 1
            if ToInt(pool[i].vote_count, 0) > ToInt(pool[best].vote_count, 0) then best = i
        end for
        out.Push(pool[best])
        pool.Delete(best)
    end while
    return out
end function

function Folder_TraktMedia(src as object) as string
    mt = UCase(Str_Of(src.mediaType))
    if mt = "TV" or mt = "SHOW" or mt = "SERIES" then return "show"
    return "movie"
end function

function Folder_TraktRequest(src as object, media as string) as dynamic
    client = Key_TraktId(St_Integrations())
    listId = Str_Any(src.traktListId).Trim()
    if client = "" or listId = "" then return invalid
    if media = "" then media = Folder_TraktMedia(src)
    sortBy = LCase(Str_Of(src.sortBy).Trim())
    allowed = { rank: true, added: true, title: true, released: true, runtime: true, popularity: true, percentage: true, votes: true }
    if not allowed.DoesExist(sortBy) then sortBy = "rank"
    sortHow = LCase(Str_Of(src.sortHow).Trim())
    if sortHow <> "desc" then sortHow = "asc"
    headers = { "Content-Type": "application/json", "trakt-api-version": "2", "trakt-api-key": client }
    url = "https://api.trakt.tv/lists/" + listId.EncodeUriComponent() + "/items/" + media + "?extended=full,images&page=1&limit=60&sort_by=" + sortBy + "&sort_how=" + sortHow
    return { url: url, headers: headers }
end function

function Folder_TraktGet(req as object, auth as boolean) as object
    headers = {}
    for each k in req.headers
        headers[k] = req.headers[k]
    end for
    if auth then headers["Authorization"] = "Bearer " + St_Integrations().traktToken
    return Http_Request("GET", req.url, headers, invalid, 20000)
end function

function Folder_TraktMetas(src as object, first as dynamic, firstCode as integer) as object
    out = []
    media = Folder_TraktMedia(src)
    req = Folder_TraktRequest(src, media)
    if req = invalid
        Folder_Fail("Trakt", 0)
        return out
    end if
    r = { code: firstCode, json: first }
    token = St_Integrations().traktToken <> ""
    if r.code = 0 or r.code = 429 or r.code >= 500
        r = Folder_TraktGet(req, false)
    end if
    if r.code = 403 or r.code = 0
        for each ua in ["Nuvio/" + CreateObject("roAppInfo").GetVersion(), "okhttp/4.12.0", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"]
            r2 = Folder_TraktRaw(req, ua)
            if r2.code >= 200 and r2.code < 300
                r = r2
                exit for
            end if
            if r2.code <> 0 then r = r2
        end for
    end if
    if (r.code = 401 or r.code = 403 or r.code = 404) and token
        r2 = Folder_TraktGet(req, true)
        if r2.code >= 200 and r2.code < 300 or r.code = 0 then r = r2
    end if
    if (type(r.json) <> "roArray" or r.json.Count() = 0) and r.code >= 200 and r.code < 300
        r = Folder_TraktGet(Folder_TraktRequest(src, "movie,show"), token)
    end if
    if r.code = 403
        alt = Folder_TraktOwnerRequest(req, Str_Any(src.traktListId).Trim(), media, token)
        if alt <> invalid
            r2 = Folder_TraktGet(alt, token)
            if r2.code >= 200 and r2.code < 300 then r = r2
        end if
    end if
    if type(r.json) <> "roArray"
        if r.code = 404
            Folder_Fail(L("Trakt: lista privada o eliminada"), r.code)
        else
            Folder_Fail("Trakt" + Folder_TraktWhy(r) + " · " + L("lista") + " " + Str_Any(src.traktListId), r.code)
        end if
        return out
    end if
    for each entry in r.json
        if type(entry) = "roAssociativeArray"
            kindKey = media
            e = entry[kindKey]
            if type(e) <> "roAssociativeArray"
                kindKey = Str_Of(entry["type"])
                if kindKey = "movie" or kindKey = "show" then e = entry[kindKey]
            end if
            if type(e) = "roAssociativeArray"
                ids = e.ids
                if type(ids) <> "roAssociativeArray" then ids = {}
                id = Str_Of(ids.imdb)
                if id = "" and ids.tmdb <> invalid then id = "tmdb:" + Str_Any(ids.tmdb)
                if id <> "" and Str_Of(e.title) <> ""
                    kind = "movie"
                    if kindKey = "show" then kind = "series"
                    poster = ""
                    if Left(id, 2) = "tt" then poster = "https://images.metahub.space/poster/medium/" + id + "/img"
                    if poster = "" then poster = Folder_TraktImage(e.images, ["poster"])
                    back = Folder_TraktImage(e.images, ["fanart", "banner", "thumb"])
                    if back = "" and Left(id, 2) = "tt" then back = "https://images.metahub.space/background/medium/" + id + "/img"
                    out.Push({ id: id, type: kind, name: Str_Of(e.title), poster: poster, background: back, description: Str_Of(e.overview), releaseInfo: Str_Any(e.year), logo: Folder_TraktImage(e.images, ["logo", "clearart"]) })
                end if
            end if
        end if
    end for
    return out
end function

sub Folder_Fail(name as string, code as integer)
    if m.folderFails = invalid then m.folderFails = []
    text = name
    if code > 0
        text = text + " (" + code.ToStr() + ")"
    else if code = 0
        text = text + " (" + L("sin respuesta") + ")"
    end if
    for each f in m.folderFails
        if f = text then return
    end for
    m.folderFails.Push(text)
end sub

function Folder_TraktImage(images as dynamic, keys as object) as string
    if type(images) <> "roAssociativeArray" then return ""
    for each k in keys
        list = images[k]
        if type(list) = "roArray" and list.Count() > 0 and IsStr(list[0]) and list[0] <> ""
            path = list[0]
            if Left(path, 4) <> "http" then path = "https://" + path
            return path
        end if
    end for
    return ""
end function

function Folder_MdbMetas(src as object, integ as object) as object
    out = []
    r = Mdb_Get("/lists/" + Str_Any(src.listId) + "/items?limit=40", integ, 20000)
    data = r.json
    lists = []
    if type(data) = "roArray" then lists.Push(data)
    if type(data) = "roAssociativeArray"
        if type(data.movies) = "roArray" then lists.Push(data.movies)
        if type(data.shows) = "roArray" then lists.Push(data.shows)
    end if
    for each list in lists
        for each it in list
            if type(it) = "roAssociativeArray"
                id = Str_Of(it.imdb_id)
                if id = "" and it.id <> invalid then id = "tmdb:" + Str_Any(it.id)
                kind = "movie"
                if LCase(Str_Of(it.mediatype)) = "show" then kind = "series"
                if id <> "" and Str_Of(it.title) <> "" then out.Push({ id: id, type: kind, name: Str_Of(it.title), poster: Str_Of(it.poster), background: "", description: "", releaseInfo: Str_Any(it.release_year) })
            end if
        end for
    end for
    return out
end function

function Folder_Back(folder as object) as string
    if Str_Of(folder.backdrop) <> "" then return folder.backdrop
    return Str_Of(folder.cover)
end function

function Disc_Filter(cat as object) as string
    if type(cat.extra) = "roArray"
        for each e in cat.extra
            if type(e) = "roAssociativeArray" and Bool_Of(e.isRequired, false) and type(e.options) = "roArray" and e.options.Count() > 0 then return LCase(Str_Of(e.name))
        end for
    end if
    return "genre"
end function

function Disc_Usable(cat as object) as boolean
    if not Addon_RequiresExtra(cat) then return true
    if type(cat.extra) <> "roArray" then return false
    for each e in cat.extra
        if type(e) = "roAssociativeArray" and Bool_Of(e.isRequired, false)
            if type(e.options) <> "roArray" or e.options.Count() = 0 then return false
        end if
    end for
    return true
end function

function Disc_Genres(cat as object) as object
    out = []
    want = Disc_Filter(cat)
    if type(cat.extra) = "roArray"
        for each e in cat.extra
            if type(e) = "roAssociativeArray" and LCase(Str_Of(e.name)) = want and type(e.options) = "roArray"
                for each o in e.options
                    if IsStr(o) and o.Trim() <> "" then out.Push(o.Trim())
                end for
            end if
        end for
    end if
    if out.Count() = 0 and type(cat.genres) = "roArray"
        for each o in cat.genres
            if IsStr(o) and o.Trim() <> "" then out.Push(o.Trim())
        end for
    end if
    return out
end function

function Disc_Skip(cat as object) as boolean
    if type(cat.extra) = "roArray"
        for each e in cat.extra
            if type(e) = "roAssociativeArray" and LCase(Str_Of(e.name)) = "skip" then return true
        end for
    end if
    if type(cat.extraSupported) = "roArray"
        for each e in cat.extraSupported
            if IsStr(e) and LCase(e) = "skip" then return true
        end for
    end if
    return false
end function

function Folder_TraktRaw(req as object, ua as string) as object
    port = CreateObject("roMessagePort")
    t = CreateObject("roUrlTransfer")
    t.SetUrl(req.url)
    t.SetPort(port)
    t.EnableEncodings(true)
    t.RetainBodyOnError(true)
    t.SetCertificatesFile("common:/certs/ca-bundle.crt")
    t.AddHeader("Accept", "application/json")
    t.AddHeader("User-Agent", ua)
    for each k in req.headers
        t.AddHeader(k, req.headers[k])
    end for
    out = { code: 0, body: "", json: invalid }
    if not t.AsyncGetToString() then return out
    msg = wait(20000, port)
    if type(msg) = "roUrlEvent"
        out.code = msg.GetResponseCode()
        out.body = msg.GetString()
        if out.body <> "" then out.json = ParseJson(out.body)
    else
        t.AsyncCancel()
    end if
    return out
end function

function Folder_TraktWhy(r as object) as string
    body = LCase(Str_Of(r.body))
    if body = "" then return ""
    if Instr(1, body, "cloudflare") > 0 or Instr(1, body, "<html") > 0 then return " · Cloudflare"
    if type(r.json) = "roAssociativeArray"
        why = Str_Of(r.json.error_description)
        if why = "" then why = Str_Of(r.json.error)
        if why = "" then why = Str_Of(r.json.message)
        if why <> "" then return " · " + Left(why, 60)
    end if
    return ""
end function

function Folder_TraktOwnerRequest(req as object, listId as string, media as string, token as boolean) as dynamic
    info = Folder_TraktGet({ url: "https://api.trakt.tv/lists/" + listId.EncodeUriComponent(), headers: req.headers }, token)
    if type(info.json) <> "roAssociativeArray" then return invalid
    user = info.json.user
    if type(user) <> "roAssociativeArray" then return invalid
    slug = ""
    if type(user.ids) = "roAssociativeArray" then slug = Str_Of(user.ids.slug)
    if slug = "" then slug = Str_Of(user.username)
    listSlug = ""
    if type(info.json.ids) = "roAssociativeArray" then listSlug = Str_Of(info.json.ids.slug)
    if listSlug = "" then listSlug = listId
    if slug = "" then return invalid
    q = Mid(req.url, Instr(1, req.url, "?"))
    return { url: "https://api.trakt.tv/users/" + slug.EncodeUriComponent() + "/lists/" + listSlug.EncodeUriComponent() + "/items/" + media + q, headers: req.headers }
end function

function Home_IsTopTen(title as string) as boolean
    t = LCase(title).Replace("-", "").Replace("_", "").Replace(" ", "")
    return Instr(1, t, "top10") > 0 and Instr(1, t, "top100") = 0
end function
