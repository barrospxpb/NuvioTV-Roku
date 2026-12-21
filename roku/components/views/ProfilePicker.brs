sub init()
    m.row = m.top.findNode("row")
    m.items = []
    m.index = 0
end sub

' Medidas multiplas de 3 ficam exatas em 720p.
function Pick_R3(v as dynamic) as integer
    return Int(v / 3 + 0.5) * 3
end function

sub build()
    m.row.removeChildrenIndex(m.row.getChildCount(), 0)
    m.items = []
    list = m.top.profiles
    if list = invalid then list = []
    entries = []
    for each p in list
        entries.Push({ id: p.id, name: Str_Glyphs(Str_Of(p.name)), color: p.color, avatar: Str_Of(p.avatar), pin: p.pin = true })
    end for
    if entries.Count() < 8 then entries.Push({ id: "__add", name: L("Agregar"), color: "", avatar: "", pin: false })
    n = entries.Count()
    m.size = 210
    m.big = 264
    m.gap = 66
    if (n - 1) * (m.size + m.gap) + m.big > 1740
        m.gap = 48
        m.size = Int((1740 - (n - 1) * m.gap) / (n + 0.26) / 3) * 3
        if m.size > 210 then m.size = 210
        m.big = Pick_R3(m.size * 264 / 210)
    end if
    m.left = Pick_R3((1920 - (n - 1) * (m.size + m.gap) - m.big) / 2)
    for each e in entries
        g = m.row.createChild("Group")
        ring = g.createChild("Poster")
        ring.uri = "pkg:/images/prof_ring.png"
        ring.visible = false
        face = g.createChild("Group")
        circle = face.createChild("Poster")
        initial = face.createChild("Label")
        initial.horizAlign = "center"
        initial.vertAlign = "center"
        if e.id = "__add"
            circle.uri = "pkg:/images/prof_add.png"
            initial.color = "0xC9CAD0FF"
            initial.text = "+"
        else if e.avatar <> ""
            circle.uri = "pkg:/images/prof_add.png"
        else
            circle.uri = "pkg:/images/c/d220.png"
            circle.blendColor = "0x" + e.color + "FF"
            initial.color = "0xFFFFFFFF"
            initial.text = UCase(Left(e.name, 1))
        end if
        mask = invalid
        pic = invalid
        if e.avatar <> ""
            mask = face.createChild("MaskGroup")
            mask.maskUri = "pkg:/images/c/d220.png"
            pic = mask.createChild("Poster")
            pic.loadWidth = 264
            pic.loadHeight = 264
            pic.loadDisplayMode = "scaleToZoom"
            pic.uri = Mask_Circle(e.avatar, 264)
        end if
        shade = face.createChild("Poster")
        shade.uri = "pkg:/images/c/d220.png"
        shade.blendColor = "0x0D0B1254"
        badge = invalid
        lock = invalid
        if e.pin
            badge = g.createChild("Poster")
            badge.uri = "pkg:/images/prof_badge.png"
            lock = g.createChild("Poster")
            lock.uri = "pkg:/images/s/ic_lock_32.png"
        end if
        name = g.createChild("Label")
        name.horizAlign = "center"
        name.vertAlign = "center"
        name.height = 48
        name.text = e.name
        m.items.Push({ id: e.id, group: g, ring: ring, circle: circle, initial: initial, mask: mask, pic: pic, shade: shade, badge: badge, lock: lock, name: name, on: invalid })
    end for
    if m.index >= m.items.Count() then m.index = 0
    paint()
end sub

' O perfil em foco e maior; os que vem depois dele andam para a direita.
sub paint()
    x = m.left
    for i = 0 to m.items.Count() - 1
        it = m.items[i]
        focused = i = m.index
        s = m.size
        if focused then s = m.big
        it.group.translation = [x, 552 - Int(s / 2)]
        if it.on = invalid or it.on <> focused then resize(it, s, focused)
        it.on = focused
        x = x + s + m.gap
    end for
end sub

sub resize(it as object, s as integer, focused as boolean)
    it.ring.visible = focused
    it.ring.width = s + 30
    it.ring.height = s + 30
    it.ring.translation = [-15, -15]
    it.circle.width = s
    it.circle.height = s
    it.initial.width = s
    it.initial.height = s
    it.initial.font = NV_InterFont("Bold", Int(s * 0.42))
    it.shade.width = s
    it.shade.height = s
    it.shade.visible = not focused
    if it.mask <> invalid
        Mask_Apply(it.mask, s, s)
        it.pic.width = s
        it.pic.height = s
    end if
    if it.badge <> invalid
        b = Pick_R3(s * 0.28)
        ic = Pick_R3(b * 0.42)
        it.badge.width = b
        it.badge.height = b
        it.badge.translation = [s - b + 6, s - b + 6]
        it.lock.width = ic
        it.lock.height = ic
        it.lock.translation = [s - b + 6 + Int((b - ic) / 2), s - b + 6 + Int((b - ic) / 2)]
    end if
    k = m.size / 210
    it.name.width = s + m.gap - 12
    it.name.translation = [-Int((m.gap - 12) / 2), Int(s / 2) + Int(m.big / 2) + 36]
    if focused
        it.name.color = "0xFFFFFFFF"
        it.name.font = NV_InterFont("Bold", Int(39 * k))
    else
        it.name.color = "0x8E8E9CFF"
        it.name.font = NV_InterFont("Bold", Int(30 * k))
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if key = "left"
        if m.index > 0 then m.index = m.index - 1
        paint()
        return true
    else if key = "right"
        if m.index < m.items.Count() - 1 then m.index = m.index + 1
        paint()
        return true
    else if key = "OK"
        if m.items.Count() > 0 then m.top.selected = m.items[m.index].id
        return true
    end if
    return key <> "back"
end function
