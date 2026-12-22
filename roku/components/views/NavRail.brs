sub init()
    m.panel = m.top.findNode("panel")
    Nav_Shade()
    m.veil = m.top.findNode("veil")
    Nav_Veil()
    m.frame = m.top.findNode("frame")
    m.frameFor = ""
    m.pill = m.top.findNode("pill")
    m.pillBg = Nav_Cap(m.top.findNode("pillBg"), 84, 0)
    Nav_CapSet(m.pillBg, "rail_pill", 84)
    m.pillIcon = m.top.findNode("pillIcon")
    m.pillText = m.top.findNode("pillText")
    m.pillTimer = m.top.findNode("pillTimer")
    m.pillTimer.observeField("fire", "onPillTimer")
    m.pillShort = false
    m.pillFor = ""
    m.entries = m.top.findNode("entries")
    Nav_Build()
    m.index = 1
    m.top.observeField("focusedChild", "onFocusChanged")
    paint()
end sub

' Degrade do fundo do menu em faixas de cor. Com imagem, a Roku a descartava durante
' o video e, na volta, os nomes apareciam antes do fundo.
sub Nav_Shade()
    for x = 432 to 690 step 6
        alpha = Int(250 * ((697 - x) / 270.0) ^ 1.25 + 0.5)
        tone = Right("0" + StrI(alpha, 16).Trim(), 2)
        strip = m.panel.createChild("Rectangle")
        strip.translation = [x, 0]
        strip.width = 6
        strip.height = 1080
        strip.color = "0x0C0C0F" + tone
    end for
end sub

' Tres desenhos: "fixed" (menu fixo), "island" (barra moderna: capsula de vidro com os icones)
' e "card" (barra oculta: pilula no canto que abre um cartao).
function Nav_Mode() as string
    if m.top.collapsed then return "card"
    if m.top.modern then return "island"
    return "fixed"
end function

' Escurece a tela por tras da barra aberta, mais forte na esquerda.
sub Nav_Veil()
    for x = 0 to 1890 step 30
        tone = Right("0" + StrI(Int(16 + 208 * (1 - x / 1920)), 16).Trim(), 2)
        strip = m.veil.createChild("Rectangle")
        strip.translation = [x, 0]
        strip.width = 30
        strip.height = 1080
        strip.color = "0x08080A" + tone
    end for
end sub

' Capsula em tres imagens (ponta, meio, ponta); a esticada no .9.png fica torta em 720p.
function Nav_Cap(group as object, h as integer, at as integer) as object
    c = { group: group, h: h, at: at, art: "", w: -1 }
    for each side in ["l", "m", "r"]
        p = group.createChild("Poster")
        p.width = h / 2
        p.height = h
        p.translation = [at, at]
        c[side] = p
    end for
    c.m.translation = [at + h / 2, at]
    return c
end function

sub Nav_CapSet(c as object, art as string, w as integer)
    if c.art <> art
        c.art = art
        for each side in ["l", "m", "r"]
            c[side].uri = "pkg:/images/" + art + "_" + side + ".png"
        end for
    end if
    if c.w = w then return
    c.w = w
    c.m.visible = w > c.h
    if w > c.h then c.m.width = w - c.h
    c.r.translation = [c.at + w - c.h / 2, c.at]
end sub

' Lugar da barra e das linhas. Tudo multiplo de 3, exato em 720p.
sub Nav_Place(mode as string)
    n = m.defs.Count() - 1
    if mode = "island"
        stepY = 90
        gap = 36
    else
        stepY = 84
        gap = 24
    end if
    m.railH = 18 + n * stepY + gap + 72 + 18
    m.railX = 36
    m.railY = 36
    if mode = "island"
        m.railX = 57
        m.railY = Int((1080 - m.railH) / 6) * 3
    end if
    m.rowY = []
    for i = 0 to n
        y = m.railY + 18 + i * stepY
        if i > 0 then y = y + gap
        m.rowY.Push(y)
    end for
    m.lineY = 18 + 72 + Int((stepY + gap - 72) / 6) * 3
end sub

' Painel de vidro: cantos em imagem e o meio em faixas de cor (que a Roku nao descarta).
function Nav_Panel(w as integer, art as string) as object
    g = m.frame.createChild("Group")
    g.translation = [m.railX, m.railY]
    top = g.createChild("Poster")
    top.uri = "pkg:/images/" + art + "_t.png"
    top.width = w
    top.height = 48
    bottom = g.createChild("Poster")
    bottom.uri = "pkg:/images/" + art + "_b.png"
    bottom.width = w
    bottom.height = 48
    bottom.translation = [0, m.railH - 48]
    full = m.railH - 96
    ' Vidro prata: corpo mais claro so na barra fechada; borda prateada nas duas.
    silver = art = "rail_g"
    glass = silver or art = "rail_gw"
    tones = [[58, 31], [59, 32], [65, 36]]
    solid = "F5"
    if silver
        tones = [[92, 48], [94, 49], [102, 56]]
        solid = "E6"
    end if
    y = 0
    while y < full
        part = 18
        if y + part > full then part = full - y
        k = y / full
        tone = ""
        for each pair in tones
            tone = tone + Right("0" + StrI(Int(pair[0] + (pair[1] - pair[0]) * k + 0.5), 16).Trim(), 2)
        end for
        strip = g.createChild("Rectangle")
        strip.translation = [0, 48 + y]
        strip.width = w
        strip.height = part
        strip.color = "0x" + tone + solid
        y = y + part
    end while
    if silver
        ' Brilho do vidro: forte na esquerda, some no meio e volta um pouco na direita.
        for i = 0 to 12
            shine = 87 - 8 * i
            if i > 6 then shine = 39 + 3 * (i - 6)
            glow = g.createChild("Rectangle")
            glow.translation = [i * 6, 48]
            glow.width = 6
            glow.height = full
            glow.color = "0xFFFFFF" + Right("0" + StrI(shine, 16).Trim(), 2)
        end for
    end if
    for each x in [0, w - 3]
        side = g.createChild("Rectangle")
        side.translation = [x, 48]
        side.width = 3
        side.height = full
        if glass then side.color = "0xC9CBD2FF" else side.color = "0xFFFFFF2E"
    end for
    inset = 36
    if w < 200 then inset = 24
    rule = g.createChild("Rectangle")
    rule.translation = [inset, m.lineY]
    rule.width = w - inset * 2
    rule.height = 3
    if silver then rule.color = "0xFFFFFF40" else rule.color = "0xFFFFFF1F"
    return g
end function

sub Nav_Frame(mode as string, expanded as boolean)
    tag = mode + m.defs.Count().ToStr()
    if m.frameFor <> tag
        m.frameFor = tag
        m.frame.removeChildrenIndex(m.frame.getChildCount(), 0)
        m.small = invalid
        m.wide = invalid
        if mode <> "fixed"
            Nav_Place(mode)
            if mode = "island"
                m.small = Nav_Panel(78, "rail_g")
                m.wide = Nav_Panel(396, "rail_gw")
                ' Aberta, a barra moderna sobra 9 para a esquerda: os icones ficam no mesmo lugar.
                m.wide.translation = [m.railX - 9, m.railY]
            else
                m.wide = Nav_Panel(396, "rail_w")
            end if
        end if
    end if
    m.veil.visible = expanded
    if m.small <> invalid then m.small.visible = not expanded
    if m.wide <> invalid then m.wide.visible = expanded
    if m.top.blur then m.frame.opacity = 0.82 else m.frame.opacity = 1
end sub

sub Nav_Build()
    m.put = {}
    m.entries.removeChildrenIndex(m.entries.getChildCount(), 0)
    m.defs = [{ id: "profile", label: L("Perfil"), icon: "", y: 56 }]
    items = [{ id: "home", label: L("Inicio"), icon: "pkg:/images/ic_home.png" }]
    if m.top.live then items.Push({ id: "live", label: L("En vivo"), icon: "pkg:/images/ic_live.png" })
    items.Push({ id: "search", label: L("Buscar"), icon: "pkg:/images/ic_search.png" })
    if m.top.discover then items.Push({ id: "discover", label: L("Descubrir"), icon: "pkg:/images/ic_discover.png" })
    items.Push({ id: "library", label: L("Biblioteca"), icon: "pkg:/images/ic_library.png" })
    items.Push({ id: "settings", label: L("Ajustes"), icon: "pkg:/images/ic_settings.png" })
    y = 400
    for each it in items
        it.y = y
        m.defs.Push(it)
        y = y + 92
    end for
    m.nodes = []
    for each d in m.defs
        g = m.entries.createChild("Group")
        g.translation = [48, d.y]
        capBox = g.createChild("Group")
        capBox.visible = false
        cap = Nav_Cap(capBox, 72, 2)
        icon = invalid
        initial = invalid
        if d.id = "profile"
            icon = g.createChild("Poster")
            icon.uri = "pkg:/images/c/d60.png"
            icon.width = 60
            icon.height = 60
            icon.translation = [8, 8]
            mask = g.createChild("MaskGroup")
            mask.maskUri = "pkg:/images/c/d60.png"
            Mask_Apply(mask, 60, 60)
            mask.translation = [8, 8]
            m.avatar = mask.createChild("Poster")
            m.avatar.width = 60
            m.avatar.height = 60
            m.avatar.loadWidth = 120
            m.avatar.loadHeight = 120
            m.avatar.loadDisplayMode = "scaleToZoom"
            m.avatar.observeField("loadStatus", "paint")
            initial = g.createChild("Label")
            initial.width = 60
            initial.height = 60
            initial.translation = [8, 8]
            initial.horizAlign = "center"
            initial.vertAlign = "center"
            initial.font = NV_InterFont("Bold", 36)
            initial.color = "0xFFFFFFFF"
        else
            icon = g.createChild("Poster")
            icon.uri = d.icon.Replace("/images/", "/images/s/").Replace(".png", "_40.png")
            icon.width = 40
            icon.height = 40
            icon.translation = [18, 18]
        end if
        label = g.createChild("Label")
        label.translation = [104, 0]
        label.height = 76
        label.width = 300
        label.vertAlign = "center"
        label.font = NV_InterFont("Bold", 36)
        label.text = d.label
        label.visible = false
        note = invalid
        if d.id = "profile"
            note = g.createChild("Label")
            note.translation = [104, 40]
            note.width = 300
            note.height = 30
            note.vertAlign = "center"
            note.font = NV_InterFont("Regular", 22)
            note.text = L("Cambiar de perfil")
            note.visible = false
        end if
        m.nodes.Push({ group: g, note: note, cap: cap, icon: icon, initial: initial, label: label })
    end for
    if m.index <> invalid and m.index >= m.defs.Count() then m.index = m.defs.Count() - 1
    paint()
end sub

sub onDiscover()
    Nav_Build()
end sub

sub onFocusChanged()
    if m.top.hasFocus()
        for i = 0 to m.defs.Count() - 1
            if m.defs[i].id = m.top.active then m.index = i
        end for
    end if
    paint()
end sub

sub onPillTimer()
    m.pillShort = true
    paint()
end sub

sub Nav_Pill(expanded as boolean)
    show = Nav_Mode() = "card" and not expanded
    m.pill.visible = show
    if not show then return
    active = m.top.active
    if active <> m.pillFor
        m.pillFor = active
        m.pillShort = false
        m.pillTimer.control = "stop"
        m.pillTimer.control = "start"
    end if
    def = invalid
    if active = "discover" and not m.top.discover then active = "search"
    for each d in m.defs
        if d.id = active then def = d
    end for
    if def = invalid or def.icon = "" then return
    m.pillIcon.uri = def.icon.Replace("/images/", "/images/s/").Replace(".png", "_40.png")
    m.pillText.text = def.label
    ' O nome so aparece no Inicio: nas outras telas ele cobriria o titulo da pagina.
    named = active = "home" and not m.pillShort
    m.pillText.visible = named
    width = 84
    if named
        textW = m.pillText.boundingRect().width
        if textW <= 0 then textW = Len(def.label) * 16
        width = Int((75 + textW + 32) / 3) * 3
    end if
    Nav_CapSet(m.pillBg, "rail_pill", width)
    if m.top.blur then m.pillBg.group.opacity = 0.82 else m.pillBg.group.opacity = 1
end sub

sub Nav_Put(node as object, key as string, field as string, value as dynamic)
    if m.put = invalid then m.put = {}
    tag = key + "." + field
    mark = value
    if type(value) = "roArray" then mark = FormatJson(value)
    if type(mark) = "roInt" or type(mark) = "Integer" or type(mark) = "roFloat" or type(mark) = "Float" then mark = Str(mark)
    if type(mark) = "roBoolean" or type(mark) = "Boolean"
        if mark then mark = "T" else mark = "F"
    end if
    old = m.put[tag]
    if old <> invalid and old = mark then return
    m.put[tag] = mark
    if field = "visible"
        node.visible = value
    else if field = "blendColor"
        node.blendColor = value
    else if field = "color"
        node.color = value
    else if field = "width"
        node.width = value
    else if field = "height"
        node.height = value
    else if field = "translation"
        node.translation = value
    else if field = "text"
        node.text = value
    end if
end sub

sub paint()
    if m.nodes = invalid then return
    expanded = m.top.isInFocusChain()
    mode = Nav_Mode()
    Nav_Pill(expanded)
    Nav_Frame(mode, expanded)
    Nav_Put(m.entries, "entries", "visible", expanded or mode <> "card")
    Nav_Put(m.panel, "panel", "visible", expanded and mode = "fixed")
    for i = 0 to m.nodes.Count() - 1
        n = m.nodes[i]
        d = m.defs[i]
        k = "n" + i.ToStr()
        if mode = "fixed"
            Nav_Put(n.group, k, "translation", [48.0, d.y + 0.0])
            if d.id <> "profile" then Nav_Put(n.label, k + "l", "translation", [89.0, 0.0])
        else
            ' A linha tem 76 de caixa e 72 de pilula: 2 de folga de cada lado.
            edge = 10.0
            if mode = "island" then edge = 1.0
            Nav_Put(n.group, k, "translation", [m.railX + edge, m.rowY[i] - 2.0])
            Nav_Put(n.label, k + "l", "translation", [89.0, 0.0])
        end if
        Nav_Put(n.label, k + "l", "visible", expanded)
        if n.note <> invalid
            ' Na barra fixa o nome sobe um pouco e abre lugar para "Trocar de perfil".
            Nav_Put(n.note, k + "s", "visible", expanded and mode = "fixed")
            if mode = "fixed"
                Nav_Put(n.label, k + "l", "translation", [89.0, -11.0])
                Nav_Put(n.note, k + "s", "translation", [89.0, 41.0])
            end if
        end if
        Nav_Item(i, expanded, mode)
        if d.id = "profile"
            name = m.top.profileName
            Nav_Put(n.label, k + "l", "text", name)
            if name <> "" then Nav_Put(n.initial, k + "t", "text", UCase(Left(name, 1)))
            avatar = Mask_Circle(m.top.profileAvatar, 120)
            if m.avatar.uri <> avatar then m.avatar.uri = avatar
            ready = avatar <> "" and m.avatar.loadStatus = "ready"
            Nav_Put(m.avatar, "avatar", "visible", ready)
            Nav_Put(n.initial, k + "t", "visible", not ready)
        end if
    end for
end sub

sub Nav_Item(i as integer, expanded as boolean, mode as string)
    n = m.nodes[i]
    d = m.defs[i]
    k = "n" + i.ToStr()
    isActive = d.id = m.top.active and d.id <> "profile"
    isFocused = expanded and i = m.index
    Nav_Put(n.cap.group, k + "c", "visible", isFocused or isActive)
    if isFocused
        Nav_CapSet(n.cap, "glass_focus", 372)
    else if isActive
        if expanded
            Nav_CapSet(n.cap, "glass_sel", 372)
        else if mode = "island"
            Nav_CapSet(n.cap, "glass_focus", 72)
        else
            Nav_CapSet(n.cap, "glass_sel", 72)
        end if
    end if
    text = "0xD8D8E0FF"
    ink = "0xA3A4ADFF"
    if isActive then ink = "0xFFFFFFFF"
    if isActive then text = "0xFFFFFFFF"
    if mode = "island" and not expanded
        ' Na barra prata fechada a pagina atual e prateada, com o icone escuro.
        if isActive then ink = "0x0B0C0EFF" else ink = "0xF2F2F5FF"
    end if
    if isFocused
        text = "0x0B0C0EFF"
        ink = "0x0B0C0EFF"
    end if
    Nav_Put(n.label, k + "l", "color", text)
    if n.note <> invalid
        if isFocused then Nav_Put(n.note, k + "s", "color", "0x3A3B42FF") else Nav_Put(n.note, k + "s", "color", "0x9A9BA5FF")
    end if
    if d.id <> "profile"
        Nav_Put(n.icon, k + "i", "blendColor", ink)
    else if m.top.profileColor <> ""
        Nav_Put(n.icon, k + "i", "blendColor", "0x" + m.top.profileColor + "FF")
    end if
end sub

sub Nav_Move(previous as integer)
    mode = Nav_Mode()
    Nav_Item(previous, true, mode)
    Nav_Item(m.index, true, mode)
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if m.global.hasField("activity") then m.global.activity = true
    if key = "up"
        if m.index > 0
            m.index = m.index - 1
            Nav_Move(m.index + 1)
        end if
        return true
    else if key = "down"
        if m.index < m.defs.Count() - 1
            m.index = m.index + 1
            Nav_Move(m.index - 1)
        end if
        return true
    else if key = "OK"
        m.top.chosen = m.defs[m.index].id
        return true
    else if key = "right"
        m.top.leave = true
        return true
    else if key = "left"
        return true
    end if
    return false
end function
