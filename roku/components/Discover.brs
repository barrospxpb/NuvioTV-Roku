sub Disc_Setup()
    m.discoverPage = m.top.findNode("discoverPage")
    m.discoverPane = m.top.findNode("discoverPane")
    m.discoverTypes = m.top.findNode("discoverTypes")
    m.discoverBar = m.top.findNode("discoverBar")
    m.discoverRows = m.top.findNode("discoverRows")
    m.discoverStatus = m.top.findNode("discoverStatus")
    m.discoverButton = m.top.findNode("discoverButton")
    m.discoverButtonBg = m.top.findNode("discoverButtonBg")
    m.discoverButtonText = m.top.findNode("discoverButtonText")
    m.discoverButtonIcon = m.top.findNode("discoverButtonIcon")
    m.recent = m.top.findNode("recentSearches")
    m.discoverButtonText.font.size = 28
    m.discoverButtonText.text = L("Descubrir")
    heading = m.top.findNode("discoverHeading")
    heading.text = L("Descubrir")
    x = 160 + Int(heading.boundingRect().width) + 80
    if x < 560 then x = 560
    x = Int(x / 3) * 3
    m.discoverTypes.translation = [x, 60]
    m.discoverTypes.maxWidth = 1680 - x
    m.discoverPane.hint = L("↑ Géneros · OK Abrir · Atrás")
    m.discoverRows.observeField("rowItemSelected", "onRowSelected")
    m.discoverRows.observeField("rowItemFocused", "onDiscoverFocused")
    m.discoverTypes.observeField("event", "onDiscoverTypes")
    m.discoverBar.observeField("event", "onDiscoverBar")
    m.recent.observeField("event", "onRecentEvent")
    m.disc = { ready: false, types: [], typeAt: 0, genreAt: 0, cat: invalid, items: [], skip: 0, more: false, loading: false, sig: "" }
    Disc_Location()
end sub

function Disc_Where() as string
    loc = Str_Of(St_Pref("discoverLocation"))
    if loc <> "sidebar" and loc <> "off" then loc = "search"
    return loc
end function

sub Disc_Location()
    loc = Disc_Where()
    m.nav.discover = loc = "sidebar"
    m.discoverButton.visible = loc = "search"
    Disc_ButtonPaint(false)
end sub

sub Disc_ButtonPaint(on as boolean)
    if on
        m.discoverButtonBg.uri = "pkg:/images/det_focus.9.png"
        m.discoverButtonBg.blendColor = "0xFFFFFFFF"
    else
        m.discoverButtonBg.uri = "pkg:/images/det_glass.9.png"
        m.discoverButtonBg.blendColor = "0xB0B0B0FF"
    end if
    m.discoverButtonText.color = "0xFFFFFFFF"
    m.discoverButtonIcon.blendColor = "0xE4E4E4FF"
end sub

sub Disc_Show()
    cats = []
    keys = []
    if type(m.catalogs) = "roArray"
        for each c in m.catalogs
            if type(c) = "roAssociativeArray" and Str_Of(c.base) <> "" and Str_Of(c.id) <> ""
                cats.Push(c)
                keys.Push(Str_Of(c.key))
            end if
        end for
    end if
    m.discoverPane.active = true
    sig = keys.Join("|")
    if m.disc.ready and sig = m.disc.sig and m.disc.items.Count() > 0
        Pane_Paint()
        return
    end if
    m.disc.sig = sig
    m.disc.ready = true
    m.disc.types = Disc_Types(cats)
    m.disc.typeAt = 0
    m.discoverTypes.visible = m.disc.types.Count() > 0
    if m.disc.types.Count() = 0
        m.discoverBar.visible = false
        m.discoverRows.content = invalid
        m.discoverRows.visible = false
        m.discoverPane.data = {}
        m.discoverStatus.text = L("No hay catálogos cargados. Primero agrega un addon con catálogos.")
        m.discoverStatus.visible = true
        return
    end if
    items = []
    for each t in m.disc.types
        items.Push({ label: t.label })
    end for
    m.discoverTypes.selected = 0
    m.discoverTypes.items = items
    Disc_PickType(0)
end sub

sub Disc_Leave()
    Pane_Stop()
    m.discoverPane.active = false
end sub

' Junta os tipos repetidos: "movie", "Filmes" e "film" sao a mesma aba. TV ao vivo fica de fora.
function Disc_KindOf(cat as object) as string
    k = LCase(Str_Of(cat.kind))
    if k = "movie" or k = "movies" or k = "film" or k = "filme" or k = "filmes" or k = "películas" then return "movie"
    if k = "series" or k = "séries" or k = "serie" or k = "série" or k = "show" or k = "shows" then return "series"
    if k = "anime" or k = "animes" then return "anime"
    if k = "tv" or k = "channel" or k = "channels" or k = "live" or k = "iptv" then return ""
    id = LCase(Str_Of(cat.id))
    if Instr(1, id, ".movie.") > 0 or Right(id, 6) = "_movie" then return "movie"
    if Instr(1, id, ".series.") > 0 or Instr(1, id, ".tv.") > 0 or Right(id, 7) = "_series" then return "series"
    return ""
end function

' Generos que servem de aba (sem "None", anos nem numeros).
function Disc_GenreList(cat as object) as object
    out = []
    if type(cat.genres) <> "roArray" then return out
    if Str_Of(cat.filter) <> "" and Str_Of(cat.filter) <> "genre" then return out
    for each g in cat.genres
        name = LCase(g)
        if name <> "none" and name <> "all" and name <> "todos" and name <> "nenhum" and Val(g) = 0 then out.Push(g)
    end for
    return out
end function

' Quanto maior, mais o catalogo parece ser o principal do tipo.
function Disc_Score(cat as object, forGenres as boolean) as integer
    text = LCase(Str_Of(cat.id) + " " + Str_Of(cat.name))
    score = 0
    if Bool_Of(cat.skip, false) then score = score + 10
    if Instr(1, text, "discover.") > 0 or Instr(1, text, "streaming.") > 0 or Instr(1, text, "mdblist") > 0 then score = score - 40
    for each w in ["year", "language", "idioma", "search", "busca", "calendar", "watchlist", "favorit"]
        if Instr(1, text, w) > 0 then score = score - 60
    end for
    if forGenres
        for each w in ["gêner", "géner", "gener", "genre"]
            if Instr(1, text, w) > 0
                score = score + 40
                exit for
            end if
        end for
        n = Disc_GenreList(cat).Count()
        if n > 20 then n = 20
        score = score + n
    end if
    for each w in ["trending", "em alta", "tendencia", "tendência", "popular", ".top", "top "]
        if Instr(1, text, w) > 0
            score = score + 25
            exit for
        end if
    end for
    return score
end function

function Disc_Types(cats as object) as object
    out = []
    for each kind in ["movie", "series", "anime"]
        hot = invalid
        hotScore = 0
        byGenre = invalid
        genreScore = 0
        for each c in cats
            if Disc_KindOf(c) = kind
                if not Bool_Of(c.needsExtra, false)
                    s = Disc_Score(c, false)
                    if hot = invalid or s > hotScore
                        hot = c
                        hotScore = s
                    end if
                end if
                if Disc_GenreList(c).Count() > 1
                    s = Disc_Score(c, true)
                    if byGenre = invalid or s > genreScore
                        byGenre = c
                        genreScore = s
                    end if
                end if
            end if
        end for
        if hot <> invalid or byGenre <> invalid
            label = "Anime"
            if kind = "movie" then label = L("Películas")
            if kind = "series" then label = L("Series")
            tabs = []
            if hot <> invalid then tabs.Push({ label: L("En alta"), genre: "", cat: hot })
            if byGenre <> invalid
                for each g in Disc_MainGenres(Disc_GenreList(byGenre))
                    tabs.Push({ label: g.label, genre: g.genre, cat: byGenre })
                end for
            end if
            out.Push({ id: kind, label: label, tabs: tabs })
            a = "-"
            b = "-"
            if hot <> invalid then a = Str_Of(hot.name) + " (" + Str_Of(hot.id) + ")"
            if byGenre <> invalid then b = Str_Of(byGenre.name) + " (" + Str_Of(byGenre.id) + ")"
            print "[Discover] "; kind; " em alta="; a; " generos="; b; " abas="; tabs.Count()
        end if
    end for
    return out
end function

' Os generos principais, na ordem em que aparecem na barra. O primeiro nome e o mostrado em
' portugues; os outros sao os que os addons usam para o mesmo genero.
function Disc_GenreTable() as object
    return [
        ["Ação", "ação", "action", "acción", "action & adventure", "ação e aventura", "action e aventura"]
        ["Comédia", "comédia", "comedy", "comedia"]
        ["Drama", "drama"]
        ["Terror", "terror", "horror"]
        ["Suspense", "suspense", "thriller"]
        ["Romance", "romance"]
        ["Aventura", "aventura", "adventure"]
        ["Animação", "animação", "animation", "animación"]
        ["Ficção científica", "ficção científica", "sci-fi", "science fiction", "ciencia ficción", "sci-fi & fantasy", "ficção científica e fantasia"]
        ["Fantasia", "fantasia", "fantasy", "fantasía"]
        ["Crime", "crime", "crimen"]
        ["Mistério", "mistério", "mystery", "misterio"]
        ["Família", "família", "family", "familia"]
        ["Infantil", "infantil", "kids", "children", "crianças"]
        ["Documentário", "documentário", "documentary", "documental"]
        ["Reality", "reality", "reality-tv", "reality tv", "reality show"]
        ["Sobrenatural", "sobrenatural", "supernatural"]
        ["Esportes", "esportes", "esporte", "sports", "sport"]
        ["Cotidiano", "cotidiano", "slice of life"]
    ]
end function

' "Filme · 2024 · Ação, Thriller" vira "Filme · 2024 · Ação, Suspense".
function Disc_LineGenres(line as string) as string
    if L("Hoy") <> "Hoje" or line = "" then return line
    if m.genreMap = invalid
        m.genreMap = {
            "action & adventure": "Ação e aventura", "sci-fi & fantasy": "Ficção e fantasia", "war & politics": "Guerra e política", "war": "Guerra"
            "western": "Faroeste", "history": "História", "music": "Música", "biography": "Biografia", "short": "Curta", "soap": "Novela"
            "talk": "Entrevistas", "talk show": "Entrevistas", "talk-show": "Entrevistas", "news": "Notícias", "tv movie": "Filme para TV", "martial arts": "Artes marciais"
        }
        for each row in Disc_GenreTable()
            for i = 1 to row.Count() - 1
                if not m.genreMap.DoesExist(row[i]) then m.genreMap[row[i]] = row[0]
            end for
        end for
    end if
    parts = line.Split("·")
    for i = 0 to parts.Count() - 1
        names = parts[i].Split(",")
        used = {}
        out = []
        for each n in names
            word = n.Trim()
            found = m.genreMap[LCase(word)]
            if found <> invalid then word = found
            if not used.DoesExist(word) then out.Push(word)
            used[word] = true
        end for
        parts[i] = out.Join(", ")
    end for
    return parts.Join("  ·  ")
end function

function Disc_MainGenres(list as object) as object
    pt = L("Hoy") = "Hoje"
    byName = {}
    for each g in list
        key = LCase(g.Trim())
        if not byName.DoesExist(key) then byName[key] = g
    end for
    out = []
    for each line in Disc_GenreTable()
        for i = 1 to line.Count() - 1
            if byName.DoesExist(line[i])
                label = Str_Glyphs(byName[line[i]])
                if pt then label = line[0]
                out.Push({ label: label, genre: byName[line[i]] })
                exit for
            end if
        end for
    end for
    ' Addon com nomes proprios: mostra os primeiros, como vieram.
    if out.Count() < 4
        out = []
        for each g in list
            if out.Count() < 16 then out.Push({ label: Str_Glyphs(g), genre: g })
        end for
    end if
    print "[Discover] generos do addon ("; list.Count(); "): "; list.Join(", ")
    return out
end function

sub Disc_PickType(at as integer)
    if at < 0 or at >= m.disc.types.Count() then return
    m.disc.typeAt = at
    m.disc.genreAt = 0
    tabs = m.disc.types[at].tabs
    items = []
    for each t in tabs
        items.Push({ label: t.label })
    end for
    m.discoverBar.visible = tabs.Count() > 1
    if tabs.Count() > 1
        m.discoverRows.translation = [150, 282]
        m.discoverStatus.translation = [160, 520]
        m.discoverPane.topY = 300
        m.discoverPane.hint = L("↑ Géneros · OK Abrir · Atrás")
    else
        ' Sem generos (Anime): a grade sobe para nao sobrar um vao.
        m.discoverRows.translation = [150, 186]
        m.discoverStatus.translation = [160, 424]
        m.discoverPane.topY = 204
        m.discoverPane.hint = L("OK Abrir · Atrás")
    end if
    m.discoverBar.selected = 0
    m.discoverBar.items = items
    Disc_Load(true)
end sub

sub Disc_Load(reset as boolean)
    if m.disc.typeAt >= m.disc.types.Count() then return
    kindTab = m.disc.types[m.disc.typeAt]
    if m.disc.genreAt >= kindTab.tabs.Count() then return
    pick = kindTab.tabs[m.disc.genreAt]
    if reset
        Pane_Stop()
        m.disc.items = []
        m.disc.skip = 0
        m.disc.more = true
        m.disc.cat = pick.cat
        m.disc.useKind = Str_Of(pick.cat.kind)
        m.discoverRows.content = CreateObject("roSGNode", "ContentNode")
        m.discoverRows.visible = false
        m.discoverPane.data = {}
        m.discoverStatus.text = L("Cargando...")
        m.discoverStatus.visible = true
    end if
    if m.discTask <> invalid
        m.discTask.unobserveField("result")
        m.discTask.control = "STOP"
    end if
    task = CreateObject("roSGNode", "DiscoverTask")
    task.base = pick.cat.base
    task.kind = m.disc.useKind
    if kindTab.id <> "anime" then task.altKind = kindTab.id
    task.catalogId = pick.cat.id
    task.genre = pick.genre
    task.filter = Str_Of(pick.cat.filter)
    task.skip = m.disc.skip
    task.observeField("result", "onDiscoverResult")
    task.control = "RUN"
    m.discTask = task
    m.disc.loading = true
end sub

sub onDiscoverResult(event as object)
    task = event.getRoSGNode()
    if m.discTask = invalid or not task.isSameNode(m.discTask) then return
    m.discTask = invalid
    m.disc.loading = false
    r = task.result
    if type(r) <> "roAssociativeArray" then r = { items: [], count: 0, error: "" }
    seen = {}
    for each it in m.disc.items
        seen[Str_Of(it.kind) + ":" + Str_Of(it.metaId)] = true
    end for
    fresh = []
    for each it in r.items
        k = Str_Of(it.kind) + ":" + Str_Of(it.metaId)
        if not seen.DoesExist(k)
            seen[k] = true
            fresh.Push(it)
        end if
    end for
    cat = m.disc.cat
    if Str_Of(r.kind) <> "" then m.disc.useKind = r.kind
    m.disc.skip = m.disc.skip + ToInt(r.count, 0)
    m.disc.more = fresh.Count() > 0 and cat <> invalid and Bool_Of(cat.skip, false)
    Disc_Append(fresh)
    if m.disc.items.Count() = 0
        m.discoverRows.visible = false
        title = L("No se encontró contenido")
        if Str_Of(r.error) <> "" and Str_Of(r.error) <> "ok" then title = title + chr(10) + Str_Of(r.error)
        m.discoverStatus.text = title + chr(10) + L("Prueba con otro género")
        m.discoverStatus.visible = true
        if m.discFocus = "rows" then Disc_ToBar()
    end if
end sub

sub Disc_Append(fresh as object)
    if fresh.Count() = 0 then return
    root = m.discoverRows.content
    if root = invalid
        root = CreateObject("roSGNode", "ContentNode")
        m.discoverRows.content = root
    end if
    perRow = 5
    for each it in fresh
        m.disc.items.Push(it)
        row = invalid
        n = root.getChildCount()
        if n > 0 then row = root.getChild(n - 1)
        if row = invalid or row.getChildCount() >= perRow then row = root.createChild("ContentNode")
        Content_Item(row, it)
    end for
    if not m.discoverRows.visible
        m.discoverRows.visible = true
        m.discoverStatus.visible = false
        m.discoverRows.rowItemSize = [[198, 297]]
        m.discoverRows.rowHeights = [330]
        m.discoverRows.jumpToRowItem = [0, 0]
        if m.discFocus = "rows" and m.page = "discover" and m.area = "page" and not overlayOpen() then m.discoverRows.setFocus(true)
        Pane_Paint()
    end if
end sub

sub onDiscoverFocused()
    Ambient_Poke()
    hideExpanded()
    focus = m.discoverRows.rowItemFocused
    root = m.discoverRows.content
    if type(focus) <> "roArray" or root = invalid then return
    Pane_Paint()
    if focus[0] >= root.getChildCount() - 2 and m.disc.more and not m.disc.loading then Disc_Load(false)
end sub

sub Disc_ToBar()
    m.discFocus = "bar"
    if not m.discoverBar.visible then m.discFocus = "type"
    if m.page <> "discover" or m.area <> "page" or overlayOpen() then return
    Disc_Focus()
end sub

sub Disc_ToRows()
    m.discFocus = "rows"
    if m.discoverRows.visible
        m.discoverRows.setFocus(true)
        Pane_Paint()
    else if not Bool_Of(m.disc.loading, false)
        Disc_ToBar()
    end if
end sub

sub onDiscoverTypes()
    ev = m.discoverTypes.event
    if ev = invalid or m.page <> "discover" then return
    if ev.type = "left"
        focusNav()
    else if ev.type = "change"
        Disc_PickType(ev.index)
    else if ev.type = "down"
        if m.discoverBar.visible then Disc_ToBar() else Disc_ToRows()
    end if
end sub

sub onDiscoverBar()
    ev = m.discoverBar.event
    if ev = invalid or m.page <> "discover" then return
    if ev.type = "left"
        focusNav()
    else if ev.type = "change"
        m.disc.genreAt = ev.index
        Disc_Load(true)
    else if ev.type = "up"
        m.discFocus = "type"
        m.discoverTypes.setFocus(true)
    else if ev.type = "down"
        Disc_ToRows()
    end if
end sub

function Disc_Key(key as string) as boolean
    if m.discoverRows.isInFocusChain()
        if key = "up"
            Disc_ToBar()
            return true
        end if
        if key = "left" or key = "back"
            focusNav()
            return true
        end if
        return false
    end if
    if key = "back"
        if Disc_Where() = "search"
            m.area = "page"
            showPage("search")
        else
            focusNav()
        end if
        return true
    end if
    return false
end function

sub Disc_Focus()
    if m.discFocus = "rows" and m.discoverRows.visible
        m.discoverRows.setFocus(true)
    else if m.discFocus = "type" or not m.discoverBar.visible
        m.discFocus = "type"
        m.discoverTypes.setFocus(true)
    else
        m.discFocus = "bar"
        m.discoverBar.setFocus(true)
    end if
end sub

sub Recent_Refresh()
    list = St_SearchHistory()
    show = list.Count() > 0 and Str_Of(m.keyboard.text).Trim() = "" and not searchHasResults()
    m.recent.items = list
    m.recent.visible = show
    if show
        m.searchStatus.visible = false
    else if m.searchFocus = "recent"
        m.searchFocus = "keyboard"
    end if
end sub

sub onRecentEvent()
    ev = m.recent.event
    if ev = invalid then return
    if ev.type = "left"
        m.searchFocus = "keyboard"
        m.keyboard.setFocus(true)
    else if ev.type = "clear"
        St_ClearSearches()
        m.searchFocus = "keyboard"
        Recent_Refresh()
        m.keyboard.setFocus(true)
        Search_Idle()
    else if ev.type = "remove"
        St_RemoveSearch(Str_Of(ev.query))
        Recent_Refresh()
        if not m.recent.visible
            m.searchFocus = "keyboard"
            m.keyboard.setFocus(true)
            Search_Idle()
        end if
    else if ev.type = "search"
        q = Str_Of(ev.query)
        St_AddSearch(q)
        m.keyboard.text = q
        m.searchFocus = "results"
        m.recent.visible = false
        runSearch(q)
    end if
end sub

sub Search_Idle()
    if m.recent.visible then return
    m.searchStatus.text = L("Escribe para buscar películas y series en tus addons.")
    m.searchStatus.visible = true
end sub
