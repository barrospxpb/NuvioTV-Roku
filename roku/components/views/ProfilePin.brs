sub init()
    L_Texts(["forgot"])
    m.heading = m.top.findNode("heading")
    m.support = m.top.findNode("support")
    m.boxGroup = m.top.findNode("boxes")
    m.keyGroup = m.top.findNode("keys")
    m.value = ""
    m.failed = false
    m.keyIndex = 0
    m.boxes = []
    for i = 0 to 3
        g = m.boxGroup.createChild("Group")
        g.translation = [i * 126, 0]
        bg = g.createChild("Poster")
        bg.width = 102
        bg.height = 120
        dot = g.createChild("Poster")
        dot.uri = "pkg:/images/c/d32.png"
        dot.width = 27
        dot.height = 27
        dot.translation = [37, 46]
        dot.blendColor = "0xF2F2F4FF"
        m.boxes.Push({ bg: bg, dot: dot })
    end for
    labels = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "del", "0", "back"]
    m.keys = []
    w = 195
    h = 120
    for i = 0 to labels.Count() - 1
        col = i mod 3
        row = Int(i / 3)
        g = m.keyGroup.createChild("Group")
        g.translation = [col * 219, row * 144]
        pill = g.createChild("Poster")
        pill.width = w
        pill.height = h
        icon = invalid
        lb = invalid
        if labels[i] = "del" or labels[i] = "back"
            icon = g.createChild("Poster")
            sz = 42
            if labels[i] = "del" then icon.uri = "pkg:/images/s/ic_backspace_36.png" else icon.uri = "pkg:/images/s/ic_close_26.png"
            if labels[i] = "back" then sz = 33
            icon.width = sz
            icon.height = sz
            icon.translation = [Int((w - sz) / 2), Int((h - sz) / 2)]
        else
            lb = g.createChild("Label")
            lb.width = w
            lb.height = h
            lb.horizAlign = "center"
            lb.vertAlign = "center"
            lb.font = NV_InterFont("Bold", 48)
            lb.text = labels[i]
        end if
        m.keys.Push({ id: labels[i], pill: pill, icon: icon, label: lb })
    end for
    paint()
end sub

sub reset()
    m.value = ""
    m.failed = false
    m.keyIndex = 0
    who = m.top.face
    if who = invalid
        m.heading.text = m.top.name
    else
        m.heading.text = L("Hola,") + " " + Str_Glyphs(m.top.name)
    end if
    ' O PIN das categorias de TV fica so neste Roku; o site do Nuvio nao redefine.
    m.top.findNode("forgot").visible = who <> invalid
    paintFace(who)
    paint()
    paintSupport()
end sub

sub paintFace(who as object)
    g = m.top.findNode("avatar")
    g.removeChildrenIndex(g.getChildCount(), 0)
    s = 192
    circle = facePart(g, "Poster", s)
    if who = invalid
        circle.uri = "pkg:/images/prof_add.png"
        lock = facePart(g, "Poster", 66)
        lock.uri = "pkg:/images/s/ic_lock_44.png"
        lock.translation = [63, 63]
        return
    end if
    ring = facePart(g, "Poster", s + 24)
    ring.uri = "pkg:/images/prof_ring.png"
    ring.translation = [-12, -12]
    if Str_Of(who.avatar) = ""
        circle.uri = "pkg:/images/c/d220.png"
        circle.blendColor = "0x" + Str_Of(who.color) + "FF"
        initial = facePart(g, "Label", s)
        initial.horizAlign = "center"
        initial.vertAlign = "center"
        initial.font = NV_InterFont("Bold", 81)
        initial.color = "0xFFFFFFFF"
        initial.text = UCase(Left(Str_Glyphs(m.top.name), 1))
        return
    end if
    circle.uri = "pkg:/images/prof_add.png"
    mask = g.createChild("MaskGroup")
    mask.maskUri = "pkg:/images/c/d220.png"
    Mask_Apply(mask, s, s)
    pic = facePart(mask, "Poster", s)
    pic.loadWidth = 264
    pic.loadHeight = 264
    pic.loadDisplayMode = "scaleToZoom"
    pic.uri = Mask_Circle(who.avatar, 264)
end sub

function facePart(parent as object, kind as string, s as integer) as object
    p = parent.createChild(kind)
    p.width = s
    p.height = s
    return p
end function

sub onError()
    if m.top.error = "" then return
    m.failed = true
    m.value = ""
    paint()
    paintSupport()
end sub

sub paintSupport()
    if m.top.working
        m.support.text = L("Verificando...")
        m.support.color = "0xB9BAC1FF"
    else if m.failed and m.top.error <> ""
        m.support.text = m.top.error
        m.support.color = "0xFF8E8EFF"
    else
        m.support.text = L("Ingresa tu PIN.")
        m.support.color = "0xB9BAC1FF"
    end if
end sub

sub paint()
    for i = 0 to 3
        b = m.boxes[i]
        filled = i < Len(m.value)
        active = i = Len(m.value) and Len(m.value) < 4
        b.dot.visible = filled
        art = "pin_box"
        if m.failed
            art = "pin_box_err"
        else if active
            art = "pin_box_on"
        end if
        b.bg.uri = "pkg:/images/" + art + ".png"
    end for
    for i = 0 to m.keys.Count() - 1
        k = m.keys[i]
        on = i = m.keyIndex
        if on then k.pill.uri = "pkg:/images/pin_key_on.png" else k.pill.uri = "pkg:/images/pin_key.png"
        ink = "0xFFFFFFFF"
        if on then ink = "0x0B0C0EFF"
        if k.label <> invalid then k.label.color = ink
        if k.icon <> invalid then k.icon.blendColor = ink
    end for
end sub

sub padPress(id as string)
    if m.top.working then return
    if id = "back"
        m.top.cancel = true
        return
    end if
    if id = "del"
        if Len(m.value) > 0 then m.value = Left(m.value, Len(m.value) - 1)
    else if Len(m.value) < 4
        if m.failed
            m.failed = false
            m.top.error = ""
        end if
        m.value = m.value + id
    end if
    paint()
    paintSupport()
    if Len(m.value) = 4
        submitted = m.value
        m.value = ""
        m.top.pin = submitted
        paint()
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    col = m.keyIndex mod 3
    if key = "left"
        if col > 0 then m.keyIndex = m.keyIndex - 1
    else if key = "right"
        if col < 2 then m.keyIndex = m.keyIndex + 1
    else if key = "up"
        if m.keyIndex >= 3 then m.keyIndex = m.keyIndex - 3
    else if key = "down"
        if m.keyIndex < 9 then m.keyIndex = m.keyIndex + 3
    else if key = "OK"
        padPress(m.keys[m.keyIndex].id)
        return true
    else if key = "replay" or key = "rewind"
        padPress("del")
        return true
    else if key = "back"
        m.top.cancel = true
        return true
    end if
    paint()
    return true
end function
