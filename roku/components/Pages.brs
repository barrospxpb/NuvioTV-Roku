sub showPage(name as string)
    Gif_Hide()
    if name <> "home" then Poster_Stop()
    if name <> "folder" and Bool_Of(m.folderPaged, false) then Folder_Reset()
    hideExpanded()
    m.page = name
    if name = "folder"
        if Bool_Of(m.folderReturnLibrary, false) then m.nav.active = "library" else m.nav.active = "home"
    else
        m.nav.active = name
    end if
    m.homePage.visible = name = "home"
    m.searchPage.visible = name = "search"
    m.discoverPage.visible = name = "discover"
    m.libraryPage.visible = name = "library" or name = "folder"
    if name <> "library" then m.libraryView.visible = false
    if name <> "folder" then m.folderReturnLibrary = false
    Live_ShowPage(name = "live")
    m.hero.visible = false
    m.hero.homeRefined = name = "home"
    if name <> "folder" and Bool_Of(m.libraryGrid, false)
        m.libraryGrid = false
        Grid_Layout()
    end if
    if name = "home"
        if m.needsReload or not m.homeLoaded
            loadHome()
            return
        end if
        refreshContinueRow()
        if m.homeRows.visible
            m.hero.visible = true
            showHeroFor(getRowItem(m.homeRows, m.homeRows.rowItemFocused))
        end if
    else if name = "library"
        buildLibrary()
    else if name = "folder"
        m.libraryRows.visible = true
        m.libraryEmpty.visible = false
        if Bool_Of(m.folderPaged, false)
            m.hero.visible = false
            Folder_Focus()
        else
            m.hero.visible = true
            showHeroFor(getRowItem(m.libraryRows, [0, 0]))
        end if
    else if name = "search"
        m.searchFocus = "keyboard"
        Recent_Refresh()
    else if name = "discover"
        m.discFocus = "bar"
        Disc_Show()
    end if
    if m.area = "page" and not overlayOpen() then focusPage()
end sub

sub Focus_Scene()
    node = m.top.focusedChild
    deepest = invalid
    guard = 0
    while node <> invalid and guard < 30
        deepest = node
        if node.isSameNode(m.top) then exit while
        inner = node.focusedChild
        if inner = invalid or inner.isSameNode(node) then exit while
        node = inner
        guard = guard + 1
    end while
    if deepest <> invalid and not deepest.isSameNode(m.top) then deepest.setFocus(false)
    m.top.setFocus(true)
end sub

sub focusPage()
    if m.top.dialog <> invalid then return
    if m.page = "home"
        if m.homeRows.visible and m.homeRows.content <> invalid and m.homeRows.content.getChildCount() > 0
            m.homeRows.setFocus(true)
        else
            Focus_Scene()
        end if
    else if m.page = "discover"
        Disc_Focus()
    else if m.page = "search"
        if m.searchFocus = "results" and searchHasResults()
            m.searchRows.setFocus(true)
        else if m.searchFocus = "recent" and m.recent.visible
            m.recent.setFocus(true)
        else if m.searchFocus = "button" and m.discoverButton.visible
            m.discoverButton.setFocus(true)
            Disc_ButtonPaint(true)
        else
            m.searchFocus = "keyboard"
            m.keyboard.setFocus(true)
        end if
    else if m.page = "live" and m.livePage <> invalid
        m.livePage.setFocus(true)
    else if m.page = "library"
        m.libraryView.setFocus(true)
    else if m.page = "folder"
        if m.libraryRows.visible
            if Bool_Of(m.folderPaged, false) and Bool_Of(m.folderHeader, false) and m.folderTabs.Count() > 0
                m.top.findNode("folderTabs").setFocus(true)
                Folder_PaintTabs()
            else
                m.libraryRows.setFocus(true)
            end if
        else
            Focus_Scene()
        end if
    end if
end sub

sub applyRowSizes(rows as object)
    root = rows.content
    sizes = []
    heights = []
    labels = []
    names = Bool_Of(St_Pref("posterLabels"), false)
    if root <> invalid
        cwLandscape = St_Pref("cwStyle") <> "poster"
        for i = 0 to root.getChildCount() - 1
            row = root.getChild(i)
            shape = "poster"
            if row.hasField("shape") then shape = row.shape
            if Cw_IsRow(row) and cwLandscape then shape = "card"
            more = row.hasField("gridPart") and row.gridPart > 0
            extra = 0
            named = names and not Cw_IsRow(row) and shape <> "hero"
            if named then extra = 44
            if row.hasField("labels") then row.labels = named else row.addFields({ labels: named })
            labels.Push(not more and shape <> "hero")
            if shape = "hero"
                sizes.Push([1600, 500])
                heights.Push(560)
            else if shape = "card"
                sizes.Push([400, 225])
                if more then heights.Push(249) else heights.Push(305)
            else if shape = "landscape"
                sizes.Push([356, 200])
                if more then heights.Push(224 + extra) else heights.Push(280 + extra)
            else if shape = "square"
                sizes.Push([240, 240])
                if more then heights.Push(264 + extra) else heights.Push(320 + extra)
            else
                sizes.Push([200, 300])
                if more then heights.Push(324 + extra) else heights.Push(380 + extra)
            end if
        end for
    end if
    if sizes.Count() = 0
        sizes.Push([200, 300])
        heights.Push(380)
        labels.Push(true)
    end if
    if rows.isSameNode(m.libraryRows) and Bool_Of(m.folderPaged, false)
        for i = 0 to sizes.Count() - 1
            shape = "poster"
            if root <> invalid and i < root.getChildCount() and root.getChild(i).hasField("shape") then shape = Str_Of(root.getChild(i).shape)
            if shape = "landscape"
                sizes[i] = [340, 192]
            else if shape = "square"
                sizes[i] = [240, 240]
            else
                sizes[i] = [200, 300]
            end if
            if root <> invalid and i < root.getChildCount() then root.getChild(i).labels = false
            heights[i] = sizes[i][1] + 30
            labels[i] = false
        end for
    end if
    rows.rowItemSize = sizes
    rows.rowHeights = heights
    rows.showRowLabel = labels
end sub

function Home_Mode() as string
    mode = Str_Of(St_Pref("homeLayout"))
    if mode = "grid" or mode = "classic" then return mode
    return "modern"
end function

function Home_Grid() as boolean
    return Home_Mode() = "grid"
end function

sub Grid_Layout()
    if m.homeRows = invalid or m.hero = invalid or m.libraryRows = invalid then return
    mode = Home_Mode()
    if mode = "modern"
        m.homeRows.translation = [152, 560]
        m.homeRows.numRows = 2
        m.homeRows.rowFocusAnimationStyle = "fixedFocus"
    else
        m.homeRows.translation = [152, 150]
        m.homeRows.numRows = 4
        if mode = "grid" then m.homeRows.rowFocusAnimationStyle = "floatingFocus" else m.homeRows.rowFocusAnimationStyle = "fixedFocus"
    end if
    m.homeRows.vertFocusAnimationStyle = "fixedFocus"
    m.hero.wide = mode <> "modern" or Bool_Of(St_Pref("heroFull"), false)
    if Bool_Of(m.libraryGrid, false) then style = "floatingFocus" else style = "fixedFocus"
    m.libraryRows.rowFocusAnimationStyle = style
    Home_CarouselTimer()
end sub

function Home_Decorate(content as object) as object
    if content = invalid then return content
    mode = Home_Mode()
    if mode = "modern" then return content
    hero = invalid
    if Bool_Of(St_Pref("heroSection"), true) then hero = Hero_Row(content)
    if mode = "grid" then content = Grid_Wrap(content, true)
    if hero <> invalid then content.insertChild(hero, 0)
    return content
end function

function Hero_Row(content as object) as dynamic
    chosen = St_Pref("heroCatalogs")
    wanted = {}
    if type(chosen) = "roArray"
        for each k in chosen
            if IsStr(k) and k <> "" then wanted[k] = true
        end for
    end if
    picked = []
    fallback = []
    for i = 0 to content.getChildCount() - 1
        row = content.getChild(i)
        if not Cw_IsRow(row) and row.hasField("key") and row.getChildCount() > 0
            first = row.getChild(0)
            if first.itemType <> "folder"
                if wanted.DoesExist(Hero_Key(row.key)) then picked.Push(row)
                if fallback.Count() < 3 then fallback.Push(row)
            end if
        end if
    end for
    if picked.Count() = 0
        if wanted.Count() > 0 then return invalid
        picked = fallback
    end if
    hero = CreateObject("roSGNode", "ContentNode")
    hero.id = "herocar"
    hero.addFields({ key: "herocar", shape: "hero" })
    seen = {}
    for n = 0 to 19
        for each row in picked
            if n < row.getChildCount() and hero.getChildCount() < 10
                item = row.getChild(n)
                id = Str_Of(item.metaId)
                art = Str_Of(item.background) <> "" or Left(id, 2) = "tt"
                if art and not seen.DoesExist(id)
                    seen[id] = true
                    copy = Grid_Copy(item)
                    copy.addFields({ heroCard: true })
                    hero.appendChild(copy)
                end if
            end if
        end for
    end for
    if hero.getChildCount() = 0 then return invalid
    return hero
end function

function Hero_Key(key as string) as string
    return key.Replace("|", "_")
end function

function Home_FocusRow() as dynamic
    if m.homeRows = invalid or m.homeRows.content = invalid then return invalid
    focus = m.homeRows.rowItemFocused
    if type(focus) <> "roArray" or focus.Count() < 1 then return invalid
    return m.homeRows.content.getChild(focus[0])
end function

sub Home_HeroState()
    if m.page <> "home"
        m.hero.bare = false
        m.hero.dots = { count: 0, index: 0 }
        return
    end if
    if not m.hero.visible and not Bool_Of(m.heroHidden, false) then return
    mode = Home_Mode()
    bare = false
    show = true
    dots = { count: 0, index: 0 }
    if mode <> "modern"
        row = Home_FocusRow()
        if row <> invalid and row.id = "herocar"
            focus = m.homeRows.rowItemFocused
            dots = { count: row.getChildCount(), index: focus[1] }
        else if mode = "classic" and Bool_Of(St_Pref("classicGradient"), false)
            bare = true
        else
            show = false
        end if
    end if
    m.hero.bare = bare
    m.hero.dots = dots
    m.heroHidden = not show
    m.hero.visible = show
end sub

sub Home_CarouselTimer()
    if m.carouselTimer = invalid
        m.carouselTimer = m.top.createChild("Timer")
        m.carouselTimer.repeat = true
        m.carouselTimer.duration = 10
        m.carouselTimer.observeField("fire", "onCarouselTimer")
    end if
    m.carouselTimer.control = "stop"
    m.carouselWait = 1
    if Home_Mode() <> "modern" and Bool_Of(St_Pref("heroSection"), true) then m.carouselTimer.control = "start"
end sub

sub onCarouselTimer()
    if m.page <> "home" or m.area <> "page" or overlayOpen() or m.busy or not m.homeRows.isInFocusChain()
        m.carouselWait = 1
        return
    end if
    row = Home_FocusRow()
    if row = invalid or row.id <> "herocar" or row.getChildCount() < 2
        m.carouselWait = 1
        return
    end if
    if m.carouselWait > 0
        m.carouselWait = m.carouselWait - 1
        return
    end if
    focus = m.homeRows.rowItemFocused
    nxt = focus[1] + 1
    if nxt >= row.getChildCount() then nxt = 0
    m.homeRows.jumpToRowItem = [focus[0], nxt]
end sub

function Grid_Cols(shape as string) as integer
    if shape = "landscape" or shape = "card" then return 4
    if shape = "square" then return 6
    return 7
end function

function Grid_Wrap(content as object, cap as boolean) as object
    if content = invalid then return content
    if m.gridFull = invalid or cap then m.gridFull = {}
    root = CreateObject("roSGNode", "ContentNode")
    rows = []
    for i = 0 to content.getChildCount() - 1
        rows.Push(content.getChild(i))
    end for
    for each row in rows
        if Cw_IsRow(row) or row.id = "herocar" or row.getChildCount() = 0
            root.appendChild(row)
        else
            Grid_Split(root, row, cap)
        end if
    end for
    return root
end function

sub Grid_Split(root as object, row as object, cap as boolean)
    items = []
    for i = 0 to row.getChildCount() - 1
        items.Push(row.getChild(i))
    end for
    shape = "poster"
    if row.hasField("shape") then shape = Str_Of(row.shape)
    cols = Grid_Cols(shape)
    key = Home_RowKey(row)
    shown = items.Count()
    more = cap and shown > cols * 3 and items[shown - 1].itemType <> "seeall"
    if more
        shown = cols * 3 - 1
        m.gridFull[key] = { title: Str_Of(row.title), items: items }
    end if
    row.removeChildrenIndex(row.getChildCount(), 0)
    if not row.hasField("gridPart") then row.addFields({ gridPart: 0 })
    part = 0
    chunk = row
    for i = 0 to shown - 1
        if i > 0 and i mod cols = 0
            root.appendChild(chunk)
            part = part + 1
            chunk = Grid_Chunk(row, key, part)
        end if
        chunk.appendChild(items[i])
    end for
    if more
        if chunk.getChildCount() >= cols
            root.appendChild(chunk)
            part = part + 1
            chunk = Grid_Chunk(row, key, part)
        end if
        tile = CreateObject("roSGNode", "ContentNode")
        tile.title = L("Ver todo")
        tile.addFields({ itemType: "seeall", gridKey: key, metaId: "", idx: shown })
        chunk.appendChild(tile)
    end if
    root.appendChild(chunk)
end sub

function Grid_Chunk(row as object, key as string, part as integer) as object
    chunk = CreateObject("roSGNode", "ContentNode")
    chunk.id = row.id
    extra = { key: key + "#" + part.ToStr(), gridPart: part }
    for each name in ["shape", "pinned"]
        if row.hasField(name) then extra[name] = row.getField(name)
    end for
    chunk.addFields(extra)
    return chunk
end function

function Item_Fields() as object
    return ["itemType", "metaId", "videoId", "background", "metaLine", "episodeLabel", "progress", "altIds", "logo", "rating", "fallback", "idx", "badge", "kicker", "subtitle", "watched", "portrait", "remote", "gif", "heroVideo", "colTitle", "hideTitle", "folder", "released", "cwSeason", "cwEpisode", "cwNext", "cwAt"]
end function

function Grid_Copy(src as object) as object
    node = CreateObject("roSGNode", "ContentNode")
    node.title = src.title
    node.HDPosterUrl = src.HDPosterUrl
    node.description = src.description
    extra = {}
    for each name in Item_Fields()
        if src.hasField(name)
            value = src.getField(name)
            if value <> invalid then extra[name] = value
        end if
    end for
    node.addFields(extra)
    return node
end function

sub Grid_SeeAll(tile as object)
    key = Str_Of(tile.gridKey)
    title = ""
    if m.gridFull <> invalid and m.gridFull.DoesExist(key) then title = m.gridFull[key].title
    if type(m.catalogs) = "roArray"
        for each c in m.catalogs
            if type(c) = "roAssociativeArray" and Str_Of(c.key) = key
                if title = "" then title = Str_Of(c.name)
                source = { provider: "addon", base: Str_Of(c.base), type: Str_Of(c.kind), catalogId: Str_Of(c.id), title: title, skip: Bool_Of(c.skip, false), filter: Str_Of(c.filter) }
                Folder_Open(title, { title: title, sources: [source] })
                return
            end if
        end for
    end if
    if m.gridFull = invalid or not m.gridFull.DoesExist(key) then return
    info = m.gridFull[key]
    row = CreateObject("roSGNode", "ContentNode")
    row.title = info.title
    shape = "poster"
    parent = tile.getParent()
    if parent <> invalid and parent.hasField("shape") then shape = Str_Of(parent.shape)
    row.addFields({ shape: shape, key: "all:" + key })
    for i = 0 to info.items.Count() - 1
        copy = Grid_Copy(info.items[i])
        if copy.hasField("idx") then copy.idx = i
        row.appendChild(copy)
    end for
    source = CreateObject("roSGNode", "ContentNode")
    source.appendChild(row)
    hideExpanded()
    m.folderTitle = info.title
    m.libraryRows.content = invalid
    m.libraryGrid = true
    Grid_Layout()
    m.libraryRows.content = Grid_Wrap(source, false)
    applyRowSizes(m.libraryRows)
    m.area = "page"
    showPage("folder")
end sub

sub refreshContinueRow()
    root = m.homeRows.content
    if root = invalid then return
    at = 0
    first = root.getChild(0)
    if first <> invalid and first.id = "herocar" then at = 1
    while root.getChildCount() > at and Cw_IsRow(root.getChild(at))
        root.removeChildIndex(at)
    end while
    rows = Content_ContinueRows()
    for i = rows.Count() - 1 to 0 step -1
        root.insertChild(rows[i], at)
    end for
    applyRowSizes(m.homeRows)
    if root.getChildCount() > 0 and not m.emptyState.visible then m.homeRows.visible = true
end sub

function Cw_IsRow(row as dynamic) as boolean
    if row = invalid then return false
    return row.id = "cw" or row.id = "cwup"
end function

sub buildLibrary()
    m.libraryGrid = false
    Grid_Layout()
    root = CreateObject("roSGNode", "ContentNode")
    saved = St_Library()
    rows = []
    source = Track_LibSource(St_Integrations())
    sourceName = L("Local")
    if Str_Of(St_Integrations().nuvioAccess) <> "" then sourceName = L("Cuenta")
    hasWatchlist = false
    if source <> ""
        cache = St_ReadFile("tlib_" + St_ActiveProfile().id)
        if type(cache) = "roAssociativeArray" and Str_Of(cache.source) = source and type(cache.rows) = "roArray"
            for each cachedRow in cache.rows
                if type(cachedRow) = "roAssociativeArray" and type(cachedRow.items) = "roArray"
                    rowKey = Str_Of(cachedRow.key)
                    if rowKey = "watchlist" then hasWatchlist = true
                    if rowKey = "watchlist" or Left(rowKey, 5) = "list:" then rows.Push(cachedRow)
                end if
            end for
        end if
        if hasWatchlist
            if source = "trakt" then sourceName = "Trakt" else sourceName = "MDBList"
        end if
    end if
    ' A missing or malformed external cache must not hide the current profile's saved items.
    ' A valid empty external watchlist is still authoritative; do not resurrect removed titles.
    if not hasWatchlist then rows.Unshift({ key: "watchlist", title: L("Mi lista"), items: saved })
    pattern = Poster_Pattern("library")
    for each r in rows
        if type(r) = "roAssociativeArray" and type(r.items) = "roArray" and r.items.Count() > 0
            row = root.createChild("ContentNode")
            row.title = Str_Of(r.title)
            section = "lists"
            if Str_Of(r.key) = "watchlist" then section = "saved"
            row.addFields({ libSection: section })
            for each e in r.items
                if type(e) = "roAssociativeArray"
                    poster = Str_Of(e.poster)
                    fallback = ""
                    if pattern <> ""
                        custom = Poster_Custom(pattern, Str_Of(e.id), "", Str_Of(e.kind))
                        if custom <> ""
                            fallback = poster
                            poster = custom
                        end if
                    end if
                    item = Content_Item(row, {
                        fallback: fallback
                        title: Str_Of(e.name)
                        poster: poster
                        description: Str_Of(e.description)
                        kind: Str_Of(e.kind)
                        metaId: Str_Of(e.id)
                        videoId: ""
                        background: ""
                        metaLine: TypeLabel(Str_Of(e.kind))
                        episodeLabel: ""
                        progress: 0.0
                    })
                    if m.metaCache <> invalid
                        cached = m.metaCache[item.metaId]
                        if cached <> invalid
                            item.rating = Str_Of(cached.imdbRating)
                            item.metaLine = Meta_Line(item.itemType, cached)
                            if item.description = "" then item.description = Str_OneLine(cached.description)
                        end if
                    end if
                end if
            end for
        end if
    end for
    ' Collections are the existing profile-synchronized Nuvio folders, not a new sync path.
    Lib_CollectionRows(root)
    ' Lists show personal lists only. The cloud shortcut is not a saved list.
    m.libraryRows.visible = false
    m.libraryRows.content = invalid
    m.libraryEmpty.visible = false
    m.hero.visible = false
    if m.heroDelay <> invalid then m.heroDelay.control = "stop"
    m.heroTimer.control = "stop"
    m.libraryView.profileKey = St_ActiveProfile().id
    m.libraryView.sourceName = sourceName
    m.libraryView.data = root
    m.libraryView.visible = true
    if source = "" and saved.Count() = 0 then Lib_TryRecover()
end sub

' One read-only recovery attempt per profile/session, using the existing Nuvio library RPC.
' Do not initiate an account push, merge accounts, or overwrite pending local changes.
sub Lib_TryRecover()
    if m.libraryReadTask <> invalid or m.accountTask <> invalid or m.pushTask <> invalid or m.progressTask <> invalid then return
    integ = St_Integrations()
    if Str_Of(integ.nuvioAccess) = "" or not Nuvio_Configured(integ) then return
    p = St_ActiveProfile()
    idx = ToInt(p.remote, 0)
    if idx <= 0 then return
    if Bool_Of(St_SyncDirty(p.id).library, false) then return
    pending = St_Get("libops_" + p.id, invalid)
    if type(pending) = "roArray" and pending.Count() > 0 then return
    if m.libraryReadTried = invalid then m.libraryReadTried = {}
    if m.libraryReadTried.DoesExist(p.id) then return
    m.libraryReadTried[p.id] = true
    m.libraryReadToken = integ.nuvioAccess
    m.libraryReadTask = CreateObject("roSGNode", "AccountTask")
    m.libraryReadTask.mode = "nuvioLibraryRead"
    m.libraryReadTask.params = { pid: p.id, remote: idx }
    m.libraryReadTask.observeField("result", "onLibraryRecovered")
    m.libraryReadTask.control = "RUN"
end sub

sub onLibraryRecovered(event as object)
    task = event.getRoSGNode()
    if m.libraryReadTask = invalid or not task.isSameNode(m.libraryReadTask) then return
    m.libraryReadTask = invalid
    r = task.result
    token = m.libraryReadToken
    m.libraryReadToken = invalid
    if r = invalid or not Bool_Of(r.ok, false) then return
    if type(r.items) <> "roArray" or r.items.Count() = 0 then return
    p = St_ActiveProfile()
    integ = St_Integrations()
    if p.id <> Str_Of(r.pid) or ToInt(p.remote, 0) <> ToInt(r.remote, -1) then return
    if token <> integ.nuvioAccess or Track_LibSource(integ) <> "" then return
    if m.accountTask <> invalid or m.pushTask <> invalid or m.progressTask <> invalid then return
    if St_Library().Count() > 0 or Bool_Of(St_SyncDirty(p.id).library, false) then return
    pending = St_Get("libops_" + p.id, invalid)
    if type(pending) = "roArray" and pending.Count() > 0 then return
    St_Set("library_" + p.id, r.items)
    if m.page = "library" and not overlayOpen() and not m.busy then buildLibrary()
end sub

sub Lib_CollectionRows(root as object)
    cols = St_ReadFile("collections_" + St_ActiveProfile().id)
    if type(cols) <> "roArray" then return
    for each col in cols
        if type(col) = "roAssociativeArray" and type(col.folders) = "roArray"
            row = root.createChild("ContentNode")
            row.title = Str_Glyphs(Str_Of(col.title))
            row.addFields({ libSection: "collection" })
            for each folder in col.folders
                if type(folder) = "roAssociativeArray" and type(folder.sources) = "roArray" and folder.sources.Count() > 0
                    cover = Img_Fix(Str_Of(folder.cover))
                    if cover = "" then cover = Img_Fix(Str_Of(col.backdrop))
                    item = Content_Item(row, {
                        title: Str_Glyphs(Str_Of(folder.title))
                        poster: cover
                        logo: Img_Fix(Str_Of(folder.logo))
                        kind: "folder"
                        metaId: "folder:" + Str_Of(col.id) + ":" + Str_Of(folder.id)
                        metaLine: row.title
                        background: Img_Fix(Str_Of(folder.backdrop))
                    })
                    item.addFields({ folder: { title: Str_Of(folder.title), sources: folder.sources, backdrop: Str_Of(folder.backdrop) } })
                end if
            end for
        end if
    end for
end sub

sub onLibraryChosen(event as object)
    if m.page <> "library" or m.busy or overlayOpen() then return
    item = event.getData()
    if item = invalid then return
    Ambient_Poke()
    if Cloud_IsItem(item)
        Cloud_Open()
        return
    end if
    if item.itemType = "folder"
        if not item.hasField("folder") then return
        m.folderReturnLibrary = true
        openFolder(item)
        return
    end if
    openDetails(item)
end sub

function searchHasResults() as boolean
    root = m.searchRows.content
    return root <> invalid and root.getChildCount() > 0
end function

function searchKey(key as string) as boolean
    inResults = m.searchRows.isInFocusChain()
    if m.searchFocus = "button" and m.discoverButton.hasFocus()
        if key = "up" or key = "back"
            Search_ToKeyboard()
            return true
        end if
        if key = "OK"
            Disc_ButtonPaint(false)
            m.area = "page"
            showPage("discover")
            return true
        end if
        if key = "right"
            Search_ToRight()
            return true
        end if
        if key = "left"
            Disc_ButtonPaint(false)
            focusNav()
            return true
        end if
        return true
    end if
    if key = "back"
        focusNav()
        return true
    end if
    if inResults
        if key = "left"
            Search_ToKeyboard()
            return true
        end if
        return false
    end if
    if key = "right"
        Search_ToRight()
        return true
    end if
    if key = "down" and m.discoverButton.visible and m.keyboard.isInFocusChain()
        m.searchFocus = "button"
        m.discoverButton.setFocus(true)
        Disc_ButtonPaint(true)
        return true
    end if
    if key = "left"
        focusNav()
        return true
    end if
    return false
end function

sub Search_ToKeyboard()
    Disc_ButtonPaint(false)
    m.searchFocus = "keyboard"
    m.keyboard.setFocus(true)
end sub

sub Search_ToRight()
    if searchHasResults() and m.searchRows.visible
        Disc_ButtonPaint(false)
        m.searchFocus = "results"
        m.searchRows.setFocus(true)
        if Str_Of(m.lastQuery) <> "" then St_AddSearch(m.lastQuery)
    else if m.recent.visible
        Disc_ButtonPaint(false)
        m.searchFocus = "recent"
        m.recent.setFocus(true)
    end if
end sub

sub onSearchText()
    Ambient_Poke()
    m.searchText.text = m.keyboard.text
    m.searchTimer.control = "stop"
    if m.keyboard.text.Trim() = ""
        if m.searchTask <> invalid
            m.searchTask.unobserveField("row")
            m.searchTask.unobserveField("done")
            m.searchTask.control = "STOP"
            m.searchTask = invalid
        end if
        m.lastQuery = ""
        m.searchRows.content = CreateObject("roSGNode", "ContentNode")
        m.searchRows.visible = false
        Recent_Refresh()
        Search_Idle()
        return
    end if
    m.recent.visible = false
    m.searchTimer.control = "start"
end sub

sub onSearchTimer()
    query = m.keyboard.text.Trim()
    if Len(query) >= 2 and query <> m.lastQuery then runSearch(query)
end sub

sub runSearch(query as string)
    text = query.Trim()
    if text = "" then return
    m.lastQuery = text
    m.searchText.text = text
    if m.keyboard.isInFocusChain() then m.searchFocus = "keyboard"
    if m.manifests.Count() = 0
        m.searchStatus.text = L("Primero agrega addons.")
        m.searchStatus.visible = true
        return
    end if
    if m.searchTask <> invalid
        m.searchTask.unobserveField("row")
        m.searchTask.unobserveField("done")
        m.searchTask.control = "STOP"
    end if
    m.recent.visible = false
    m.searchRoot = CreateObject("roSGNode", "ContentNode")
    m.searchRows.content = m.searchRoot
    m.searchRows.visible = false
    m.searchStatus.text = L("Buscando ") + Chr(34) + text + Chr(34) + "..."
    m.searchStatus.visible = true
    m.searchTask = CreateObject("roSGNode", "SearchTask")
    m.searchTask.manifests = m.manifests
    m.searchTask.query = text
    m.searchTask.limit = m.prefs.rowSize
    m.searchTask.observeField("row", "onSearchRow")
    m.searchTask.observeField("done", "onSearchDone")
    m.searchTask.control = "RUN"
end sub

sub onSearchRow(event as object)
    task = event.getRoSGNode()
    if m.searchTask = invalid or not task.isSameNode(m.searchTask) then return
    row = task.row
    if row = invalid then return
    m.searchRoot.appendChild(row)
    if not m.searchRows.visible
        m.searchRows.content = m.searchRoot
        m.searchRows.visible = true
        m.searchStatus.visible = false
        if m.searchFocus = "results" and m.page = "search" and m.area = "page" and not overlayOpen() then m.searchRows.setFocus(true)
    end if
end sub

sub onSearchDone(event as object)
    task = event.getRoSGNode()
    if m.searchTask = invalid or not task.isSameNode(m.searchTask) then return
    m.searchTask = invalid
    if task.searchable = 0
        m.searchStatus.text = L("Ninguno de tus addons tiene búsqueda. Agrega uno que la tenga, como Cinemeta o TMDB.")
        m.searchStatus.visible = true
    else if m.searchRoot.getChildCount() = 0
        m.searchStatus.text = L("Sin resultados para ") + Chr(34) + m.lastQuery + Chr(34) + "."
        m.searchStatus.visible = true
    end if
end sub


' Dedicated collection / See all screen. No changes to playback or account storage.
sub Folder_Reset()
    ' Disarm callbacks before releasing nodes or changing focus. The RowList
    ' belongs to both the collection and library pages.
    wasPaged = Bool_Of(m.folderPaged, false)
    m.folderLeaving = true
    m.folderPaged = false
    m.folderMore = false
    m.folderFetching = true
    m.folderHeader = false
    Folder_StopArtwork()
    m.folderBrandUri = ""
    m.top.findNode("folderClockTimer").control = "stop"
    oldTask = m.folderTask
    m.folderTask = invalid
    if oldTask <> invalid
        oldTask.unobserveField("content")
        oldTask.control = "STOP"
    end if
    host = m.top.findNode("folderTabs")
    if wasPaged
        if m.libraryRows.isInFocusChain() or host.isInFocusChain() then Focus_Scene()
        m.libraryRows.visible = false
        m.libraryRows.content = invalid
        m.top.findNode("folderArt").uri = ""
        m.top.findNode("folderBrand").uri = ""
        m.top.findNode("folderStatus").text = ""
    end if
    m.folderTabs = []
    m.folderTabAt = 0
    if host.getChildCount() > 0 then host.removeChildrenIndex(host.getChildCount(), 0)
    m.folderSources = []
    m.folderSeen = {}
    m.folderPending = []
    m.folderPendingAt = 0
    m.folderSkip = 0
    panel = m.top.findNode("folderPanel")
    if panel <> invalid then panel.visible = false
    if m.libraryRows <> invalid
        m.libraryRows.translation = [152, 560]
        m.libraryRows.itemSize = [1760, 380]
        m.libraryRows.numRows = 2
    end if
    m.folderFetching = false
    m.folderLeaving = false
end sub

sub Folder_Open(title as string, folder as object)
    if type(folder.sources) <> "roArray" or folder.sources.Count() = 0
        showMessage(title, L("Esta carpeta no tiene catálogos de tus addons instalados."))
        return
    end if
    Folder_Reset()
    m.folderTitle = title
    m.folderBrandUri = Img_Fix(Str_Of(folder.logo))
    for each src in folder.sources
        if type(src) = "roAssociativeArray" then m.folderSources.Push(src)
    end for
    if m.folderSources.Count() = 0 then return
    m.folderPaged = true
    m.folderHeader = true
    Folder_Clock()
    m.top.findNode("folderClockTimer").control = "start"
    Folder_Select(0)
end sub

sub Folder_Select(index as integer)
    if index < 0 or index >= m.folderSources.Count() then return
    m.folderFetching = true
    oldTask = m.folderTask
    m.folderTask = invalid
    if oldTask <> invalid
        oldTask.unobserveField("content")
        oldTask.control = "STOP"
    end if
    Folder_StopArtwork()
    m.folderIndex = index
    m.folderSkip = 0
    m.folderSeen = {}
    m.folderPending = []
    m.folderPendingAt = 0
    m.folderMore = true
    m.folderFetching = true
    m.folderGrid = true
    m.libraryGrid = true
    m.libraryRows.translation = [152, 260]
    m.libraryRows.itemSize = [1150, 330]
    m.libraryRows.numRows = 2
    m.libraryRows.rowFocusAnimationStyle = "floatingFocus"
    m.libraryRows.content = CreateObject("roSGNode", "ContentNode")
    panel = m.top.findNode("folderPanel")
    panel.visible = true
    heading = m.top.findNode("folderHeading")
    brand = m.top.findNode("folderBrand")
    heading.text = m.folderTitle
    heading.visible = true
    brand.visible = false
    Folder_BrandLayout(brand)
    onFolderBrandStatus()
    m.top.findNode("folderGlow").blendColor = Folder_BrandColor(m.folderTitle)
    src = m.folderSources[index]
    name = Str_Of(src.title)
    if name = "" then name = TypePlural(Str_Of(src["type"]))
    m.top.findNode("folderSource").text = name
    Folder_BuildTabs()
    if m.folderTabs.Count() = 0 then m.folderHeader = false
    m.top.findNode("folderArt").uri = ""
    m.top.findNode("folderArt").visible = false
    m.top.findNode("folderItemTitle").visible = true
    m.top.findNode("folderItemTitle").text = ""
    m.top.findNode("folderMeta").text = ""
    m.top.findNode("folderDesc").text = ""
    m.area = "page"
    showPage("folder")
    m.folderFetching = false
    Folder_Fetch()
end sub

sub Folder_Pick()
    Folder_PickType("")
end sub

sub Folder_PickType(kind as string)
    items = []
    at = 0
    for i = 0 to m.folderSources.Count() - 1
        src = m.folderSources[i]
        name = Str_Of(src.title)
        if name = "" then name = TypePlural(Str_Of(src["type"]))
        if kind = "" or Folder_SourceKind(src) = kind
            if i = m.folderIndex then at = items.Count()
            items.Push({ id: i.ToStr(), label: name, checked: i = m.folderIndex })
        end if
    end for
    if items.Count() > 0 then Sheet_Open({ title: m.folderTitle, items: items, focus: at, style: "cards", width: 760 }, "folderPick", invalid)
end sub

sub Folder_Fetch()
    if not Bool_Of(m.folderPaged, false) or Bool_Of(m.folderFetching, false) or not Bool_Of(m.folderMore, false) then return
    m.folderFetching = true
    m.top.findNode("folderStatus").text = L("Cargando...")
    task = CreateObject("roSGNode", "CatalogTask")
    task.baseManifests = m.manifests
    task.folder = { title: m.folderTitle, grid: true, pageSkip: m.folderSkip, sources: [m.folderSources[m.folderIndex]] }
    task.observeField("content", "onFolderLoaded")
    m.folderTask = task
    task.control = "RUN"
end sub

sub Folder_Receive(task as object)
    if m.page <> "folder" or not Bool_Of(m.folderPaged, false) or Bool_Of(m.folderLeaving, false) then return
    incoming = task.content
    fresh = 0
    m.folderPending = []
    m.folderPendingAt = 0
    if incoming <> invalid
        for i = 0 to incoming.getChildCount() - 1
            srcRow = incoming.getChild(i)
            shape = Str_Of(srcRow.shape)
            for j = 0 to srcRow.getChildCount() - 1
                item = srcRow.getChild(j)
                key = Str_Of(item.itemType) + ":" + Str_Of(item.metaId)
                if not m.folderSeen.DoesExist(key)
                    m.folderSeen[key] = true
                    m.folderPending.Push({ item: item, shape: shape })
                    fresh = fresh + 1
                end if
            end for
        end for
    end if
    src = m.folderSources[m.folderIndex]
    provider = LCase(Str_Of(src.provider))
    count = task.folderCount
    m.folderSkip = m.folderSkip + count
    ' For add-on pages, stop on an empty page or one containing only duplicate IDs.
    m.folderMore = (provider = "" or provider = "addon") and count > 0 and fresh > 0
    m.folderFetching = false
    Folder_Append()
end sub

sub Folder_Append()
    if m.page <> "folder" or not Bool_Of(m.folderPaged, false) or Bool_Of(m.folderLeaving, false) then return
    if Bool_Of(m.folderFetching, false) then return
    root = m.libraryRows.content
    if root = invalid then return
    m.folderFetching = true
    wasEmpty = root.getChildCount() = 0
    last = m.folderPendingAt + 19
    if last >= m.folderPending.Count() then last = m.folderPending.Count() - 1
    for k = m.folderPendingAt to last
        entry = m.folderPending[k]
        shape = entry.shape
        cols = 5
        if shape = "landscape" then cols = 3
        if shape = "square" then cols = 4
        row = invalid
        if root.getChildCount() > 0 then row = root.getChild(root.getChildCount() - 1)
        if row = invalid or row.getChildCount() >= cols or Str_Of(row.shape) <> shape
            row = root.createChild("ContentNode")
            row.addFields({ shape: shape, gridPart: 1, labels: false })
        end if
        copy = Grid_Copy(entry.item)
        row.appendChild(copy)
        if copy.hasField("idx") then copy.idx = row.getChildCount() - 1
    end for
    m.folderPendingAt = last + 1
    if m.folderPendingAt >= m.folderPending.Count()
        m.folderPending = []
        m.folderPendingAt = 0
    end if
    if root.getChildCount() = 0
        m.top.findNode("folderStatus").text = L("No se encontró contenido")
    else
        m.top.findNode("folderStatus").text = ""
        applyRowSizes(m.libraryRows)
        if wasEmpty and m.area = "page" and not overlayOpen() and not m.busy
            if not Bool_Of(m.folderHeader, false) then m.libraryRows.setFocus(true)
            m.libraryRows.jumpToRowItem = [0, 0]
        end if
    end if
    m.folderFetching = false
    Folder_Paint()
    if wasEmpty and root.getChildCount() > 0 and root.getChildCount() <= 2 and m.folderPending.Count() = 0 then Folder_Fetch()
end sub

sub Folder_Focus()
    if not Bool_Of(m.folderPaged, false) or m.page <> "folder" then return
    if Bool_Of(m.folderFetching, false) or Bool_Of(m.folderLeaving, false) or overlayOpen() or m.busy then return
    if m.area <> "page" or not m.libraryRows.isInFocusChain() then return
    Folder_Paint()
    focus = m.libraryRows.rowItemFocused
    root = m.libraryRows.content
    if root = invalid or type(focus) <> "roArray" or focus.Count() < 2 then return
    if root.getChildCount() > 0 and focus[0] >= root.getChildCount() - 2
        if m.folderPending.Count() > 0
            Folder_Append()
        else
            Folder_Fetch()
        end if
    end if
end sub

sub Folder_Paint()
    if not Bool_Of(m.folderPaged, false) or m.page <> "folder" then return
    focus = m.libraryRows.rowItemFocused
    root = m.libraryRows.content
    if root = invalid or type(focus) <> "roArray" or focus.Count() < 2 then return
    item = getRowItem(m.libraryRows, focus)
    if item <> invalid
        d = heroData(item, m.metaCache[item.metaId])
        logo = Logo_Local(Str_Of(d.logo))
        art = m.top.findNode("folderArt")
        label = m.top.findNode("folderItemTitle")
        label.text = d.title
        if m.folderArtId <> item.metaId
            m.folderArtId = item.metaId
            m.folderArtTimer.control = "stop"
            if m.folderArtTask <> invalid
                m.folderArtTask.unobserveField("meta")
                m.folderArtTask.control = "STOP"
                m.folderArtTask = invalid
            end if
            if item.metaId <> "" and m.metaCache[item.metaId] = invalid then m.folderArtTimer.control = "start"
        end if
        if art.uri <> logo
            label.visible = true
            art.visible = false
            art.uri = logo
        end if
        onFolderLogoStatus()
        line = d.metaLine
        if d.rating <> "" then line = "IMDb " + d.rating + "  ·  " + line
        m.top.findNode("folderMeta").text = line
        m.top.findNode("folderDesc").text = d.description
    end if
end sub

' Art-only enrichment for the focused collection item; never touches profile data.
sub Folder_StopArtwork()
    if m.folderArtTimer <> invalid then m.folderArtTimer.control = "stop"
    oldArtTask = m.folderArtTask
    m.folderArtTask = invalid
    m.folderArtId = ""
    if oldArtTask <> invalid
        oldArtTask.unobserveField("meta")
        oldArtTask.control = "STOP"
    end if
end sub

sub onFolderArtTimer()
    if m.page <> "folder" or not Bool_Of(m.folderPaged, false) or Bool_Of(m.folderLeaving, false) then return
    if m.area <> "page" or not m.libraryRows.isInFocusChain() then return
    item = getRowItem(m.libraryRows, m.libraryRows.rowItemFocused)
    if item = invalid or item.metaId <> m.folderArtId or item.metaId = "" then return
    if m.metaCache[item.metaId] <> invalid then return
    if m.folderArtTask <> invalid then return
    task = CreateObject("roSGNode", "MetaTask")
    task.manifests = m.manifests
    task.kind = item.itemType
    task.metaId = item.metaId
    task.observeField("meta", "onFolderArtMeta")
    m.folderArtTask = task
    task.control = "RUN"
end sub

sub onFolderArtMeta(event as object)
    task = event.getRoSGNode()
    if m.folderArtTask = invalid or not task.isSameNode(m.folderArtTask) then return
    m.folderArtTask = invalid
    if m.page <> "folder" or not Bool_Of(m.folderPaged, false) then return
    if task.metaId <> m.folderArtId then return
    if task.meta <> invalid then cacheMeta(task.metaId, task.meta)
    Folder_Paint()
end sub

sub Folder_BrandLayout(brand as object)
    brand.uri = ""
    brand.width = 320
    brand.height = 100
    brand.translation = [128, 44]
    brand.loadWidth = 500
    brand.loadHeight = 150
    brandUri = m.folderBrandUri
    name = LCase(m.folderTitle.Trim())
    if name = "netflix"
        brand.width = 240
        brand.height = 65
        brand.translation = [160, 62]
        brandUri = "pkg:/images/folder_wordmark_netflix.png"
    else if name = "prime video" or name = "amazon prime video" or name = "prime" or name = "amazon prime"
        brand.width = 250
        brand.height = 77
        brand.translation = [160, 56]
        brandUri = "pkg:/images/folder_wordmark_prime.png"
    else if Instr(1, name, "globoplay") > 0
        ' The supplied wordmark has extensive transparent margins. Enlarge the
        ' original texture within the clipped header, not the grid or tabs.
        brand.width = 680
        brand.height = 290
        brand.translation = [-42, -58]
        brand.loadWidth = 850
        brand.loadHeight = 360
    end if
    brand.uri = brandUri
end sub

sub onFolderBrandStatus()
    art = m.top.findNode("folderBrand")
    ready = art.uri <> "" and art.loadStatus = "ready"
    art.visible = ready
    m.top.findNode("folderHeading").visible = not ready
end sub

sub onFolderLogoStatus()
    art = m.top.findNode("folderArt")
    ready = art.uri <> "" and art.loadStatus = "ready"
    art.visible = ready
    m.top.findNode("folderItemTitle").visible = not ready
end sub

function Folder_BrandColor(title as string) as string
    name = LCase(title.Trim())
    if name = "netflix" then return "0x81232DFF"
    if name = "prime video" or name = "primevideo" then return "0x164C78FF"
    if name = "disney+" or name = "disney plus" then return "0x213A80FF"
    if name = "globoplay" then return "0x773235FF"
    if name = "hbo max" or name = "max" then return "0x493378FF"
    return "0x303745FF"
end function

' Folder-specific header. Use real source types, never invent a catalogue.
function Folder_SourceKind(src as object) as string
    provider = LCase(Str_Of(src.provider))
    kind = LCase(Str_Of(src["type"]))
    if provider = "tmdb"
        mode = UCase(Str_Of(src.tmdbSourceType))
        if mode = "LIST" or mode = "PERSON" or mode = "DIRECTOR" then return ""
        if mode = "COLLECTION" then return "movie"
        if mode = "NETWORK" then return "series"
        kind = LCase(Str_Of(src.mediaType))
        if kind = "" then kind = "movie"
    else if provider = "trakt" or provider = "mdblist"
        return ""
    end if
    if kind = "movie" or kind = "film" then return "movie"
    if kind = "series" or kind = "tv" or kind = "show" then return "series"
    return ""
end function

sub Folder_Clock()
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    m.top.findNode("folderClock").text = Right("0" + dt.GetHours().ToStr(), 2) + ":" + Right("0" + dt.GetMinutes().ToStr(), 2)
end sub

sub Folder_BuildTabs()
    host = m.top.findNode("folderTabs")
    host.removeChildrenIndex(host.getChildCount(), 0)
    m.folderTabs = []
    activeKind = Folder_SourceKind(m.folderSources[m.folderIndex])
    x = 160
    countActive = 0
    countUnknown = 0
    for each kind in ["movie", "series"]
        first = -1
        count = 0
        for i = 0 to m.folderSources.Count() - 1
            if Folder_SourceKind(m.folderSources[i]) = kind
                if first < 0 then first = i
                count = count + 1
            end if
        end for
        if first >= 0
            if activeKind = kind then countActive = count
            label = L("Películas")
            if kind = "series" then label = L("Series")
            Folder_Tab(host, x, 168, label, first, kind, activeKind = kind)
            x = x + 180
        end if
    end for
    for each src in m.folderSources
        if Folder_SourceKind(src) = "" then countUnknown = countUnknown + 1
    end for
    if countActive > 1 or (countUnknown > 0 and m.folderSources.Count() > 1)
        pickKind = activeKind
        if countUnknown > 0 then pickKind = ""
        Folder_Tab(host, x, 318, L("Catálogo") + "  ▾", -1, pickKind, false)
    else if activeKind <> ""
        m.top.findNode("folderSource").text = ""
    end if
    m.folderTabAt = 0
    for i = 0 to m.folderTabs.Count() - 1
        if m.folderTabs[i].selected then m.folderTabAt = i
    end for
    hint = L("* Catálogo de colección")
    if m.folderTabs.Count() > 0 then hint = L("Controles de colección")
    if m.folderTabs.Count() = 0 and m.folderSources.Count() <= 1 then hint = ""
    m.top.findNode("folderHint").text = hint
    Folder_PaintTabs()
end sub

sub Folder_Tab(host as object, x as integer, w as integer, title as string, index as integer, kind as string, selected as boolean)
    group = host.createChild("Group")
    group.translation = [x, 193]
    bg = group.createChild("Poster")
    bg.width = w
    bg.height = 46
    if index >= 0
        bg.uri = "pkg:/images/lib_glass_selected_168.png"
        if not selected then bg.uri = "pkg:/images/folder_glass_168.png"
    else
        bg.uri = "pkg:/images/lib_glass_glass_318.png"
    end if
    focus = group.createChild("Poster")
    focus.width = w
    focus.height = 46
    focus.uri = "pkg:/images/lib_glass_tabfocus_" + w.ToStr() + ".png"
    if selected then focus.uri = "pkg:/images/lib_glass_focus_168.png"
    focus.visible = false
    lab = group.createChild("Label")
    lab.width = w
    lab.height = 46
    lab.horizAlign = "center"
    lab.vertAlign = "center"
    lab.font = NV_InterFont("Medium", 23)
    lab.color = "0xF2F2F2FF"
    lab.text = title
    m.folderTabs.Push({ index: index, kind: kind, selected: selected, focus: focus })
end sub

sub Folder_PaintTabs()
    if Bool_Of(m.folderLeaving, false) then return
    if m.folderTabs = invalid then return
    host = m.top.findNode("folderTabs")
    for i = 0 to m.folderTabs.Count() - 1
        m.folderTabs[i].focus.visible = host.hasFocus() and i = m.folderTabAt
    end for
end sub

function Folder_HeaderKey(key as string) as boolean
    if m.folderTabs.Count() = 0 then return false
    host = m.top.findNode("folderTabs")
    if host.hasFocus()
        if key = "left" or key = "right"
            if key = "left" and m.folderTabAt = 0
                m.folderHeader = false
                focusNav()
            else if key = "left"
                m.folderTabAt = m.folderTabAt - 1
            else if m.folderTabAt < m.folderTabs.Count() - 1
                m.folderTabAt = m.folderTabAt + 1
            end if
            Folder_PaintTabs()
            return true
        else if key = "down"
            if m.libraryRows.content = invalid then return true
            if m.libraryRows.content.getChildCount() = 0 then return true
            m.folderHeader = false
            m.libraryRows.setFocus(true)
            Folder_PaintTabs()
            Folder_Focus()
            return true
        else if key = "OK" or key = "ok"
            selectedTab = m.folderTabs[m.folderTabAt]
            if selectedTab.index < 0
                Folder_PickType(selectedTab.kind)
            else if not selectedTab.selected
                Folder_Select(selectedTab.index)
            else
                if m.libraryRows.content = invalid then return true
                if m.libraryRows.content.getChildCount() = 0 then return true
                m.folderHeader = false
                m.libraryRows.setFocus(true)
                Folder_PaintTabs()
                Folder_Focus()
            end if
            return true
        end if
    else if key = "up" and m.libraryRows.isInFocusChain()
        focusedPosition = m.libraryRows.rowItemFocused
        if type(focusedPosition) <> "roArray" then return false
        if focusedPosition.Count() = 0 then return false
        if focusedPosition[0] = 0
            m.folderHeader = true
            host.setFocus(true)
            Folder_PaintTabs()
            return true
        end if
    end if
    return false
end function
