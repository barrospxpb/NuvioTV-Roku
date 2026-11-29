' Dedicated, bounded library viewport. No network calls or account mutations here.
sub init()
    m.controls = m.top.findNode("controls")
    m.tiles = m.top.findNode("tiles")
    m.heading = m.top.findNode("heading")
    m.clock = m.top.findNode("clock")
    m.clockTimer = m.top.findNode("clockTimer")
    m.clockTimer.observeField("fire", "Lib_Clock")
    m.savedCount = 0
    m.collectionCount = 0
    m.summary = m.top.findNode("summary")
    m.empty = m.top.findNode("empty")
    m.hint = m.top.findNode("hint")
    m.section = 0
    m.filter = 0
    m.order = 0
    m.mode = 0
    m.listAt = 0
    m.index = 0
    m.start = 0
    m.header = true
    m.chipAt = 0
    m.profile = ""
    m.entries = []
    m.lists = []
    m.chips = []
    m.slots = []
    m.slotMode = -1
    m.paintedStart = -1
    m.top.observeField("focusedChild", "Lib_Paint")
    m.top.observeField("visible", "Lib_Visible")
end sub

sub Lib_Visible()
    if not m.top.visible
        m.clockTimer.control = "stop"
        ' Release poster textures when leaving the library; keep navigation state.
        for each slot in m.slots
            slot.art.uri = ""
        end for
        m.paintedStart = -1
    else
        Lib_Clock()
        m.clockTimer.control = "start"
        Lib_Render()
    end if
end sub

sub Lib_Clock()
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    m.clock.text = Right("0" + dt.GetHours().ToStr(), 2) + ":" + Right("0" + dt.GetMinutes().ToStr(), 2)
end sub

sub Lib_OnData()
    if m.top.profileKey <> m.profile
        m.profile = m.top.profileKey
        m.section = 0
        m.filter = 0
        m.order = 0
        m.mode = 0
        m.listAt = 0
        m.index = 0
        m.start = 0
        m.header = true
        m.chipAt = 0
        m.top.currentItem = invalid
        m.entries = []
    end if
    m.i18n = invalid
    Lib_Rebuild(true)
end sub

sub Lib_Rebuild(keep as boolean)
    prevId = ""
    if keep and m.index >= 0 and m.index < m.entries.Count() then prevId = m.entries[m.index].node.metaId
    m.entries = []
    m.lists = []
    m.savedCount = 0
    m.collectionCount = 0
    root = m.top.data
    if root <> invalid
        for i = 0 to root.getChildCount() - 1
            row = root.getChild(i)
            if row.hasField("libSection")
                if row.libSection = "lists" then m.lists.Push(row)
                if row.libSection = "saved" then m.savedCount = m.savedCount + row.getChildCount()
                if row.libSection = "collection" then m.collectionCount = m.collectionCount + row.getChildCount()
            end if
        end for
        if m.listAt >= m.lists.Count() then m.listAt = 0
        for i = 0 to root.getChildCount() - 1
            row = root.getChild(i)
            if row.hasField("libSection")
                take = false
                if m.section = 0 then take = row.libSection = "saved"
                if m.section = 1 then take = row.libSection = "collection"
                if m.section = 2 and m.lists.Count() > 0 then take = row.isSameNode(m.lists[m.listAt])
                if take
                    for j = 0 to row.getChildCount() - 1
                        item = row.getChild(j)
                        kind = LCase(item.itemType)
                        allowed = m.filter = 0 or m.section = 1 or kind = "folder"
                        if m.filter = 1 and kind = "movie" then allowed = true
                        if m.filter = 2 and (kind = "series" or kind = "tv" or kind = "anime") then allowed = true
                        if allowed then m.entries.Push({ node: item, sortKey: LCase(item.title) })
                    end for
                end if
            end if
        end for
    end if
    if m.order = 1 and m.entries.Count() > 1 then m.entries.SortBy("sortKey")
    if not keep
        m.index = 0
        m.start = 0
    else if prevId <> ""
        for i = 0 to m.entries.Count() - 1
            if m.entries[i].node.metaId = prevId
                m.index = i
                exit for
            end if
        end for
    end if
    if m.index >= m.entries.Count() then m.index = m.entries.Count() - 1
    if m.index < 0 then m.index = 0
    if m.entries.Count() = 0 then m.header = true
    if m.chipAt > 5 and (m.section <> 2 or m.lists.Count() = 0) then m.chipAt = 2
    m.paintedStart = -1
    Lib_Render()
end sub

sub Lib_Render()
    if m.top.data = invalid then return
    m.heading.text = L("Biblioteca")
    m.summary.text = m.entries.Count().ToStr() + L(" títulos")
    if m.section = 0 then m.summary.text = m.summary.text + " · " + L("Tu lista para ver")
    if m.section = 1 then m.summary.text = m.summary.text + " · " + L("Colección")
    if m.section = 2 then m.summary.text = m.summary.text + " · " + L("Listas")
    m.hint.text = L("↑ Filtros  ·  OK Seleccionar  ·  * Opciones del título  ·  Volver al menú")
    Lib_Controls()
    Lib_Scroll()
    if m.slotMode <> m.mode then Lib_CreateSlots()
    Lib_PositionSlots()
    if m.top.visible and m.paintedStart <> m.start then Lib_Fill()
    m.empty.visible = m.entries.Count() = 0
    if m.section = 0
        m.empty.text = L("Tu biblioteca está vacía. Abre cualquier título y elige Mi lista para guardarlo aquí.")
        if m.filter <> 0 then m.empty.text = L("Ningún título coincide con el filtro.")
    else if m.section = 1
        m.empty.text = L("No hay colecciones sincronizadas en este perfil.")
    else
        m.empty.text = L("No hay listas disponibles en este perfil.")
        if m.filter <> 0 then m.empty.text = L("Ningún título coincide con el filtro.")
    end if
    Lib_Paint()
end sub

sub Lib_Controls()
    m.controls.removeChildrenIndex(m.controls.getChildCount(), 0)
    m.chips = []
    base = m.controls.createChild("Poster")
    base.uri = "pkg:/images/lib_glass_segment.png"
    base.translation = [160, 184]
    base.width = 512
    base.height = 56
    sep = m.controls.createChild("Rectangle")
    sep.translation = [690, 195]
    sep.width = 1
    sep.height = 34
    sep.color = "0xFFFFFF35"
    Lib_Chip(L("Guardados") + " " + m.savedCount.ToStr(), 165, 189, 168, 46, true)
    Lib_Chip(L("Colección") + " " + m.collectionCount.ToStr(), 337, 189, 174, 46, true)
    Lib_Chip(L("Listas"), 517, 189, 148, 46, true)
    filters = [L("Todos"), L("Películas"), L("Series")]
    orders = [L("Orden de la lista"), "A–Z"]
    views = [L("Carteles de biblioteca"), L("Lista")]
    Lib_Chip(L("Tipo") + " " + filters[m.filter], 708, 189, 218, 46, false)
    Lib_Chip(L("Ordenar") + " " + orders[m.order], 942, 189, 318, 46, false)
    Lib_Chip(L("Vista") + " " + views[m.mode], 1276, 189, 264, 46, false)
    if m.section = 2 and m.lists.Count() > 0
        title = m.lists[m.listAt].title + "  (" + (m.listAt + 1).ToStr() + "/" + m.lists.Count().ToStr() + ")"
        Lib_Chip(title, 160, 249, 1120, 38, false)
    end if
end sub

function Lib_GlassLayer(g as object, style as string, w as integer, h as integer) as object
    p = g.createChild("Poster")
    p.width = w
    p.height = h
    p.uri = "pkg:/images/lib_glass_" + style + "_" + w.ToStr() + ".png"
    return p
end function

sub Lib_Chip(title as string, x as integer, y as integer, w as integer, h as integer, isTab as boolean)
    g = m.controls.createChild("Group")
    g.translation = [x, y]
    base = invalid
    selected = invalid
    if isTab
        selected = Lib_GlassLayer(g, "selected", w, h)
        selected.visible = false
    else
        base = Lib_GlassLayer(g, "glass", w, h)
    end if
    focus = Lib_GlassLayer(g, "tabfocus", w, h)
    focus.visible = false
    activeFocus = invalid
    if isTab
        activeFocus = Lib_GlassLayer(g, "focus", w, h)
        activeFocus.visible = false
    end if
    lab = Lib_Label(g, [8, 0], w - 16, h, 23, isTab)
    if not isTab then lab.font = NV_InterFont("Medium", 22)
    lab.horizAlign = "center"
    lab.vertAlign = "center"
    lab.text = title
    m.chips.Push({ base: base, selected: selected, focus: focus, activeFocus: activeFocus, label: lab })
end sub

sub Lib_PositionSlots()
    topY = 282
    if m.section = 2 and m.lists.Count() > 0 then topY = 306
    for i = 0 to m.slots.Count() - 1
        if m.mode = 0
            m.slots[i].group.translation = [166 + (i mod 7) * 239, topY + Int(i / 7) * 350]
        else
            m.slots[i].group.translation = [160, topY + i * 116]
        end if
    end for
end sub

function Lib_Label(g as object, xy as object, w as integer, h as integer, size as integer, bold as boolean) as object
    lab = g.createChild("Label")
    lab.translation = xy
    lab.width = w
    lab.height = h
    if bold then lab.font = NV_InterFont("Bold", 33) else lab.font = NV_InterFont("Regular", 33)
    lab.font.size = size
    lab.color = "0xF2F2F2FF"
    lab.maxLines = 1
    return lab
end function

function Lib_Columns() as integer
    if m.mode = 0 then return 7
    return 1
end function

function Lib_Capacity() as integer
    if m.mode = 0 then return 14
    return 6
end function

sub Lib_Scroll()
    cols = Lib_Columns()
    capacity = Lib_Capacity()
    if m.index < m.start then m.start = Int(m.index / cols) * cols
    if m.index >= m.start + capacity then m.start = (Int(m.index / cols) + 1 - Int(capacity / cols)) * cols
    maxStart = (Int((m.entries.Count() + cols - 1) / cols) - Int(capacity / cols)) * cols
    if maxStart < 0 then maxStart = 0
    if m.start > maxStart then m.start = maxStart
    if m.start < 0 then m.start = 0
    m.start = Int(m.start / cols) * cols
end sub

sub Lib_CreateSlots()
    m.tiles.removeChildrenIndex(m.tiles.getChildCount(), 0)
    m.slots = []
    m.slotMode = m.mode
    for i = 0 to Lib_Capacity() - 1
        g = m.tiles.createChild("Group")
        bg = g.createChild("Poster")
        bg.uri = "pkg:/images/card.9.png"
        bg.blendColor = "0x242424FF"
        artParent = g
        if m.mode = 0 and Mask_On()
            artParent = g.createChild("MaskGroup")
            artParent.maskUri = "pkg:/images/lib_poster_mask.png"
            Mask_Apply(artParent, 202, 303)
        end if
        art = artParent.createChild("Poster")
        art.loadDisplayMode = "scaleToFit"
        art.observeField("loadStatus", "Lib_ArtStatus")
        if m.mode = 0
            bg.width = 202
            bg.height = 303
            art.width = 202
            art.height = 303
            art.loadWidth = 323
            art.loadHeight = 485
            if Mask_NeedCaps() then Mask_Caps(g, 202, 303, 15, "0x19191AFF", true)
            edge = g.createChild("Poster")
            edge.uri = "pkg:/images/lib_poster_edge.png"
            edge.width = 202
            edge.height = 303
            ring = g.createChild("Poster")
            ring.uri = "pkg:/images/lib_poster_focus.png"
            ring.width = 202
            ring.height = 303
            lab = Lib_Label(g, [0, 311], 202, 26, 20, false)
            sublab = Lib_Label(g, [0, 0], 1, 1, 20, false)
            sublab.visible = false
            rating = Lib_Label(g, [0, 0], 1, 1, 20, false)
            rating.visible = false
            watch = Lib_Label(g, [6, 6], 190, 32, 20, true)
        else
            g.translation = [160, 286 + i * 116]
            bg.width = 1655
            bg.height = 106
            art.translation = [13, 7]
            art.width = 64
            art.height = 92
            art.loadWidth = 102
            art.loadHeight = 154
            ring = g.createChild("Poster")
            ring.uri = "pkg:/images/iring.9.png"
            ring.blendColor = "0xFFFFFFFF"
            ring.width = 1655
            ring.height = 106
            lab = Lib_Label(g, [98, 14], 1195, 39, 30, true)
            sublab = Lib_Label(g, [100, 56], 1200, 36, 24, false)
            sublab.color = "0xBABABAFF"
            rating = Lib_Label(g, [1370, 33], 255, 40, 25, true)
            rating.horizAlign = "right"
            rating.color = "0xF5C518FF"
            watch = Lib_Label(g, [1280, 64], 345, 34, 20, false)
            watch.horizAlign = "right"
        end if
        ring.visible = false
        watch.color = "0xFFFFFFFF"
        m.slots.Push({ group: g, bg: bg, art: art, ring: ring, title: lab, secondary: sublab, rating: rating, watched: watch })
    end for
    m.paintedStart = -1
end sub

sub Lib_Fill()
    for i = 0 to m.slots.Count() - 1
        slot = m.slots[i]
        at = m.start + i
        slot.group.visible = at < m.entries.Count()
        if at < m.entries.Count()
            item = m.entries[at].node
            slot.title.text = item.title
            slot.secondary.text = item.metaLine
            if item.description <> "" then slot.secondary.text = item.metaLine + "  ·  " + item.description
            slot.rating.text = ""
            if item.rating <> "" then slot.rating.text = "IMDb " + item.rating
            slot.watched.text = ""
            if item.watched and m.mode = 1 then slot.watched.text = L("Visto")
            slot.fallback = item.fallback
            uri = item.HDPosterUrl
            if uri = "" then uri = item.fallback
            if slot.art.uri <> uri then slot.art.uri = uri
        else
            slot.fallback = ""
            slot.art.uri = ""
            slot.title.text = ""
            slot.secondary.text = ""
            slot.rating.text = ""
            slot.watched.text = ""
        end if
    end for
    m.paintedStart = m.start
end sub

sub Lib_ArtStatus(event as object)
    art = event.getRoSGNode()
    if not m.top.visible or art.loadStatus <> "failed" then return
    for each slot in m.slots
        if slot.art.isSameNode(art)
            if slot.fallback <> invalid and slot.fallback <> "" and art.uri <> slot.fallback then art.uri = slot.fallback
            return
        end if
    end for
end sub

sub Lib_Paint()
    if m.chips = invalid or m.slots = invalid then return
    focused = m.top.hasFocus()
    for i = 0 to m.chips.Count() - 1
        chip = m.chips[i]
        chip.label.color = "0xD8D8D8FF"
        if chip.selected <> invalid then chip.selected.visible = i = m.section
        if i = m.section then chip.label.color = "0xFFFFFFFF"
        hasCursor = focused and m.header and i = m.chipAt
        chip.focus.visible = hasCursor and i <> m.section
        if chip.activeFocus <> invalid then chip.activeFocus.visible = hasCursor and i = m.section
        if hasCursor then chip.label.color = "0xFFFFFFFF"
    end for
    m.top.currentItem = invalid
    if not m.header and m.index < m.entries.Count() then m.top.currentItem = m.entries[m.index].node
    for i = 0 to m.slots.Count() - 1
        slot = m.slots[i]
        active = focused and not m.header and m.start + i = m.index and slot.group.visible
        slot.ring.visible = active
        if active then slot.bg.blendColor = "0x3E3E3EFF" else slot.bg.blendColor = "0x242424FF"
        if active then slot.title.color = "0xFFFFFFFF" else slot.title.color = "0xD1D1D1FF"
    end for
end sub

sub Lib_ActivateChip()
    if m.chipAt <= 2
        m.section = m.chipAt
        m.filter = 0
        m.listAt = 0
        Lib_Rebuild(false)
    else if m.chipAt = 3
        if m.section = 1 then return
        m.filter = (m.filter + 1) mod 3
        Lib_Rebuild(false)
    else if m.chipAt = 4
        m.order = (m.order + 1) mod 2
        Lib_Rebuild(false)
    else if m.chipAt = 5
        m.mode = (m.mode + 1) mod 2
        m.start = 0
        Lib_Rebuild(true)
    else if m.chipAt = 6 and m.lists.Count() > 0
        m.listAt = (m.listAt + 1) mod m.lists.Count()
        Lib_Rebuild(false)
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if m.global.hasField("activity") then m.global.activity = true
    if m.header
        if key = "left"
            if m.chipAt = 0 then return false
            m.chipAt = m.chipAt - 1
        else if key = "right"
            if m.chipAt < m.chips.Count() - 1 then m.chipAt = m.chipAt + 1
        else if key = "down"
            if m.entries.Count() > 0 then m.header = false
        else if key = "OK" or key = "ok"
            Lib_ActivateChip()
            return true
        else if key = "up"
            return true
        else
            return false
        end if
        Lib_Paint()
        return true
    end if
    cols = Lib_Columns()
    if key = "left"
        if m.index mod cols = 0 then return false
        m.index = m.index - 1
    else if key = "right"
        if cols > 1 and m.index mod cols < cols - 1 and m.index + 1 < m.entries.Count() then m.index = m.index + 1
    else if key = "up"
        if m.index < cols
            m.header = true
        else
            m.index = m.index - cols
        end if
    else if key = "down"
        if m.index + cols < m.entries.Count()
            m.index = m.index + cols
        else if Int(m.index / cols) < Int((m.entries.Count() - 1) / cols)
            m.index = m.entries.Count() - 1
        end if
    else if key = "OK" or key = "ok"
        if m.index < m.entries.Count() then m.top.chosen = m.entries[m.index].node
        return true
    else
        return false
    end if
    Lib_Scroll()
    if m.paintedStart <> m.start then Lib_Fill()
    Lib_Paint()
    return true
end function
