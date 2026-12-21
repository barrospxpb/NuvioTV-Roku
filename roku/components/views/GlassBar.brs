' Barra de vidro prateado: escolhido em grafite, foco em prata.
' Andar para os lados ja troca a escolha (evento "change", depois de uma pausa curta).
sub init()
    m.back = Caps_Make(m.top.findNode("gbBack"), 72)
    Caps_Art(m.back, "bar")
    m.clip = m.top.findNode("gbClip")
    m.strip = m.top.findNode("gbStrip")
    m.pill = Caps_Make(m.top.findNode("gbPill"), 60)
    m.texts = m.top.findNode("gbTexts")
    m.wait = m.top.findNode("gbWait")
    m.nodes = []
    m.at = 0
    m.sent = 0
    m.viewW = 0
    m.total = 0
    m.wait.observeField("fire", "flush")
    m.top.observeField("focusedChild", "paint")
end sub

' Capsula em tres imagens (ponta, meio, ponta), com medidas multiplas de 3.
function Caps_Make(group as object, h as integer) as object
    c = { group: group, h: h, art: "" }
    for each side in ["l", "m", "r"]
        p = group.createChild("Poster")
        p.width = h / 2
        p.height = h
        c[side] = p
    end for
    c.m.translation = [h / 2, 0]
    return c
end function

sub Caps_Art(c as object, name as string)
    if c.art = name then return
    c.art = name
    for each side in ["l", "m", "r"]
        c[side].uri = "pkg:/images/glass_" + name + "_" + side + ".png"
    end for
end sub

sub Caps_Width(c as object, w as integer)
    c.m.width = w - c.h
    c.r.translation = [w - c.h / 2, 0]
end sub

sub build()
    ' Se so a contagem mudou, nao perde o movimento que a pessoa acabou de fazer.
    moving = m.at <> m.sent and type(m.top.items) = "roArray" and m.top.items.Count() = m.nodes.Count()
    if not moving then m.wait.control = "stop"
    m.texts.removeChildrenIndex(m.texts.getChildCount(), 0)
    m.nodes = []
    list = m.top.items
    if type(list) <> "roArray" then list = []
    font = NV_InterFont("Medium", 27)
    small = NV_InterFont("Medium", 19)
    pad = m.top.pad
    x = 0
    for each it in list
        lab = m.texts.createChild("Label")
        lab.font = font
        lab.text = it.label
        w = Int(lab.boundingRect().width) + 1
        lab.height = 60
        lab.vertAlign = "center"
        lab.translation = [x + pad, 0]
        full = w + pad * 2
        num = invalid
        if it.count <> invalid and it.count <> ""
            num = m.texts.createChild("Label")
            num.font = small
            num.text = it.count
            nw = Int(num.boundingRect().width) + 1
            num.height = 60
            num.vertAlign = "center"
            num.translation = [x + pad + w + 8, 2]
            full = full + nw + 8
        end if
        full = Int((full + 2) / 3) * 3
        m.nodes.Push({ x: x, w: full, lab: lab, num: num })
        x = x + full + 6
    end for
    m.total = x - 6
    if m.total < 0 then m.total = 0
    m.viewW = m.total
    if m.viewW > m.top.maxWidth - 12 then m.viewW = m.top.maxWidth - 12
    m.viewW = Int(m.viewW / 3) * 3
    m.back.group.visible = m.nodes.Count() > 0
    Caps_Width(m.back, m.viewW + 12)
    m.clip.clippingRect = [0, 0, m.viewW, 60]
    if moving then paint() else onSelected()
end sub

sub onSelected()
    m.at = m.top.selected
    if m.at >= m.nodes.Count() then m.at = m.nodes.Count() - 1
    if m.at < 0 then m.at = 0
    m.sent = m.at
    paint()
end sub

sub paint()
    m.pill.group.visible = m.nodes.Count() > 0
    if m.nodes.Count() = 0 then return
    focused = m.top.isInFocusChain()
    cur = m.nodes[m.at]
    Caps_Width(m.pill, cur.w)
    m.pill.group.translation = [cur.x, 0]
    if focused then Caps_Art(m.pill, "focus") else Caps_Art(m.pill, "sel")
    shift = Int(cur.x + cur.w / 2 - m.viewW / 2)
    if shift > m.total - m.viewW then shift = m.total - m.viewW
    if shift < 0 then shift = 0
    ' Comeca sempre no inicio de um item, para nao cortar nome no meio.
    for each n in m.nodes
        if n.x >= shift
            shift = n.x
            exit for
        end if
    end for
    m.strip.translation = [-shift, 0]
    for i = 0 to m.nodes.Count() - 1
        n = m.nodes[i]
        color = "0xF3F2EFB0"
        if i = m.at then color = "0xF3F2EFFF"
        if i = m.at and focused then color = "0x0B0C0EFF"
        inside = n.x >= shift and n.x + n.w <= shift + m.viewW
        n.lab.visible = inside
        if n.num <> invalid then n.num.visible = inside
        n.lab.color = color
        if n.num <> invalid
            n.num.color = color
            n.num.opacity = 0.65
        end if
    end for
end sub

sub flush()
    m.wait.control = "stop"
    if m.at = m.sent then return
    m.sent = m.at
    m.top.event = { type: "change", index: m.at }
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if m.global.hasField("activity") then m.global.activity = true
    if key = "left" or key = "right"
        target = m.at + 1
        if key = "left" then target = m.at - 1
        if target < 0
            flush()
            m.top.event = { type: "left", index: m.at }
        else if target < m.nodes.Count()
            m.at = target
            paint()
            m.wait.control = "stop"
            m.wait.control = "start"
        end if
        return true
    end if
    if key = "down" or key = "up" or key = "OK"
        flush()
        kind = key
        if key = "OK" then kind = "down"
        m.top.event = { type: kind, index: m.at }
        return true
    end if
    return false
end function
