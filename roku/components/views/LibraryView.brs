' Dedicated, bounded library viewport. No network calls or account mutations here.
sub init()
    m.controls = m.top.findNode("controls")
    m.tiles = m.top.findNode("tiles")
    m.clock = m.top.findNode("clock")
    m.clockTimer = m.top.findNode("clockTimer")
    m.clockTimer.observeField("fire", "Lib_Clock")
    m.savedCount = 0
    m.collectionCount = 0
    m.tip = m.top.findNode("tip")
    m.empty = m.top.findNode("empty")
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
    if m.empty.visible and m.top.syncPending then m.empty.text = L("Sincronizando con Nuvio...")
    Lib_Paint()
end sub

sub Lib_Controls()
    ' Build 129: text tabs with a silver line under the active one; only the focused item gets
    ' the silver pill. Chip indexes did not change: 0 Saved, 1 Collection (hidden since
    ' Build 113), 2 Lists, 3 Type, 4 Sort, 5 View, 6 list name.
    m.controls.removeChildrenIndex(m.controls.getChildCount(), 0)
    m.chips = []
    x = 160
    x = Lib_Tab(L("Guardados"), m.savedCount, x)
    m.chips.Push({ kind: "none" })
    x = Lib_Tab(L("Listas"), m.lists.Count(), x)
    Lib_Line(x, 61)
    x = x + 45

    ' Type: the three options are visible; OK still cycles them, as before.
    filters = [L("Todos"), L("Películas"), L("Series")]
    segs = []
    for i = 0 to 2
        w = Lib_TextW(filters[i], "Medium", 24)
        foc = Lib_Pill(x - 18, w + 36)
        lab = Lib_Text(m.controls, filters[i], x, 48, w + 6, 52, "Medium", 24)
        segs.Push({ foc: foc, label: lab })
        x = x + w + 44
    end for
    m.chips.Push({ kind: "seg", segs: segs })
    Lib_IconButton("ic_lib_sort.png", 24, 19, 1611)
    Lib_IconButton("ic_lib_grid.png", 23, 23, 1666)

    if m.section = 2 and m.lists.Count() > 0
        Lib_Line(x, 61)
        x = x + 45
        title = m.lists[m.listAt].title + "  (" + (m.listAt + 1).ToStr() + "/" + m.lists.Count().ToStr() + ")"
        w = Lib_TextW(title, "Medium", 24)
        if w > 1570 - x then w = 1570 - x
        foc = Lib_Pill(x - 18, w + 36)
        lab = Lib_Text(m.controls, title, x, 48, w + 6, 52, "Medium", 24)
        m.chips.Push({ kind: "list", foc: foc, label: lab })
    end if
end sub

sub Lib_Line(x as integer, y as integer)
    r = m.controls.createChild("Rectangle")
    r.translation = [x, y]
    r.width = 1
    r.height = 28
    r.color = "0xFFFFFF2E"
end sub

' Returns where the next item starts.
function Lib_Tab(title as string, count as integer, x as integer) as integer
    tw = Lib_TextW(title, "Bold", 30)
    w = tw
    if count > 0 then w = tw + 10 + Lib_TextW(count.ToStr(), "Medium", 20)
    foc = Lib_Pill(x - 18, w + 36)
    lab = Lib_Text(m.controls, title, x, 48, tw + 6, 52, "Bold", 30)
    num = invalid
    if count > 0 then num = Lib_Text(m.controls, count.ToStr(), x + tw + 10, 51, w - tw, 52, "Medium", 20)
    bar = m.controls.createChild("Rectangle")
    bar.translation = [x, 102]
    bar.width = w
    bar.height = 3
    bar.color = "0xD9DADEFF"
    m.chips.Push({ kind: "tab", foc: foc, label: lab, countLabel: num, bar: bar })
    return x + w + 44
end function

sub Lib_IconButton(iconName as string, iw as integer, ih as integer, x as integer)
    foc = Lib_Pill(x, 51)
    ic = m.controls.createChild("Poster")
    ic.uri = "pkg:/images/" + iconName
    ic.width = iw
    ic.height = ih
    ic.translation = [x + Int((52 - iw) / 2), 51 + Int((46 - ih) / 2)]
    m.chips.Push({ kind: "btn", foc: foc, icon: ic })
end sub

' Left to right on the screen. The list name sits before the two icons.
function Lib_ChipOrder() as object
    if m.chips.Count() > 6 then return [0, 2, 3, 6, 4, 5]
    return [0, 2, 3, 4, 5]
end function

function Lib_NextChip(dir as integer) as integer
    order = Lib_ChipOrder()
    for i = 0 to order.Count() - 1
        if order[i] = m.chipAt
            j = i + dir
            if j < 0 then return -1
            if j >= order.Count() then return m.chipAt
            return order[j]
        end if
    end for
    return 0
end function

function Lib_TextW(text as string, weight as string, size as integer) as integer
    if m.measure = invalid
        m.measure = m.top.createChild("Label")
        m.measure.opacity = 0
        m.fontCache = {}
    end if
    key = weight + size.ToStr()
    if not m.fontCache.DoesExist(key) then m.fontCache[key] = NV_InterFont(weight, size)
    m.measure.font = m.fontCache[key]
    m.measure.text = text
    w = Int(m.measure.boundingRect().width + 0.5)
    if w <= 0 then w = Int(Len(text) * size * 0.56)
    return w
end function

' Build 130: silver pill in three pieces. Every edge is a multiple of 3, which is a whole pixel
' on 720p TVs (2/3 scale); the stretched 9-patch came out jagged there.
function Lib_Pill(x as integer, w as integer) as object
    left = Int(x / 3) * 3
    right = Int((x + w + 2) / 3) * 3
    g = m.controls.createChild("Group")
    g.translation = [left, 51]
    parts = [["l", 0, 24], ["m", 24, right - left - 48], ["r", right - left - 24, 24]]
    for each part in parts
        if part[2] > 0
            p = g.createChild("Poster")
            p.uri = "pkg:/images/lib3_pill_" + part[0] + ".png"
            p.translation = [part[1], 0]
            p.width = part[2]
            p.height = 45
        end if
    end for
    return g
end function

function Lib_Text(parent as object, text as string, x as integer, y as integer, w as integer, h as integer, weight as string, size as integer) as object
    lab = parent.createChild("Label")
    lab.translation = [x, y]
    lab.width = w
    lab.height = h
    lab.font = NV_InterFont(weight, size)
    lab.vertAlign = "center"
    lab.maxLines = 1
    lab.text = text
    lab.color = "0xF3F2EFFF"
    return lab
end function

sub Lib_PaintChips(focused as boolean)
    ink = "0xF3F2EFFF"
    soft = "0x7E7E84FF"
    dark = "0x0B0C0EFF"
    tip = ""
    for i = 0 to m.chips.Count() - 1
        chip = m.chips[i]
        cursor = focused and m.header and i = m.chipAt
        if chip.kind = "tab"
            sel = i = m.section
            chip.foc.visible = cursor
            chip.bar.visible = sel and not cursor
            col = soft
            if sel then col = ink
            if cursor then col = dark
            chip.label.color = col
            if chip.countLabel <> invalid
                chip.countLabel.color = col
                chip.countLabel.opacity = 0.65
            end if
        else if chip.kind = "seg"
            for j = 0 to 2
                seg = chip.segs[j]
                active = j = m.filter
                seg.foc.visible = active and cursor
                col = soft
                if active then col = ink
                if active and cursor then col = dark
                seg.label.color = col
            end for
        else if chip.kind = "btn"
            chip.foc.visible = cursor
            if cursor then chip.icon.blendColor = dark else chip.icon.blendColor = "0xF3F2EFB0"
            if cursor and i = 4
                if m.order = 1 then tip = "A–Z" else tip = L("Orden de la lista")
            else if cursor
                if m.mode = 1 then tip = L("Lista") else tip = L("Carteles de biblioteca")
            end if
        else if chip.kind = "list"
            chip.foc.visible = cursor
            if cursor then chip.label.color = dark else chip.label.color = ink
        end if
    end for
    ' The icons have no text, so their current value shows below while focused.
    m.tip.text = tip
end sub

sub Lib_PositionSlots()
    for i = 0 to m.slots.Count() - 1
        if m.mode = 0
            m.slots[i].group.translation = [165 + (i mod 7) * 240, 189 + Int(i / 7) * 429]
        else
            m.slots[i].group.translation = [160, 189 + i * 116]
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
            Mask_Apply(artParent, 204, 306)
        end if
        art = artParent.createChild("Poster")
        art.loadDisplayMode = "scaleToFit"
        art.observeField("loadStatus", "Lib_ArtStatus")
        if m.mode = 0
            bg.width = 204
            bg.height = 306
            art.width = 204
            art.height = 306
            art.loadDisplayMode = "scaleToZoom"
            art.loadWidth = 323
            art.loadHeight = 485
            if Mask_NeedCaps() then Mask_Caps(g, 204, 306, 15, "0x19191AFF", true)
            ring = g.createChild("Poster")
            ring.uri = "pkg:/images/lib3_focus.png"
            ring.translation = [-15, -18]
            ring.width = 234
            ring.height = 342
            lab = Lib_Label(g, [0, 317], 204, 26, 20, false)
            lab.horizAlign = "center"
            sublab = Lib_Label(g, [0, 0], 1, 1, 20, false)
            sublab.visible = false
            rating = Lib_Label(g, [0, 0], 1, 1, 20, false)
            rating.visible = false
            watch = Lib_Label(g, [6, 6], 190, 32, 20, true)
        else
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
        m.slots.Push({ group: g, bg: bg, art: art, ring: ring, title: lab, secondary: sublab, rating: rating, watched: watch, holder: artParent, big: false })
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
    if m.mode = 0
        ' The card behind is only a placeholder; under a loaded poster it showed as a thin line.
        for each slot in m.slots
            if slot.art.isSameNode(art) then slot.bg.visible = art.loadStatus <> "ready"
        end for
    end if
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
    Lib_PaintChips(focused)
    m.top.currentItem = invalid
    if not m.header and m.index < m.entries.Count() then m.top.currentItem = m.entries[m.index].node
    for i = 0 to m.slots.Count() - 1
        slot = m.slots[i]
        active = focused and not m.header and m.start + i = m.index and slot.group.visible
        slot.ring.visible = active
        if active then slot.bg.blendColor = "0x3E3E3EFF" else slot.bg.blendColor = "0x242424FF"
        if m.mode = 0 and active <> slot.big then Lib_Zoom(slot, active)
        if active then slot.title.color = "0xFFFFFFFF" else slot.title.color = "0xD1D1D1FF"
    end for
end sub

' The focused poster grows by real size, not by scale: the rounded mask does not follow scale.
' loadWidth stays the same, so the image is not loaded again.
sub Lib_Zoom(slot as object, big as boolean)
    slot.big = big
    w = 204
    h = 306
    at = [0, 0]
    if big
        w = 216
        h = 324
        at = [-6, -9]
    end if
    masked = not slot.holder.isSameNode(slot.group)
    if masked
        slot.holder.translation = at
        Mask_Apply(slot.holder, w, h)
    else
        slot.art.translation = at
    end if
    slot.bg.translation = at
    slot.bg.width = w
    slot.bg.height = h
    slot.art.width = w
    slot.art.height = h
    if Mask_NeedCaps()
        Mask_Caps(slot.group, w, h, 15, "0x19191AFF", true)
        caps = slot.group.findNode("maskCaps")
        if caps <> invalid then caps.translation = at
    end if
    if big then slot.title.translation = [0, 331] else slot.title.translation = [0, 317]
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
            nxt = Lib_NextChip(-1)
            if nxt < 0 then return false
            m.chipAt = nxt
        else if key = "right"
            m.chipAt = Lib_NextChip(1)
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
