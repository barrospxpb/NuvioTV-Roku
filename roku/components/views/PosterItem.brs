sub init()
    m.frame = m.top.findNode("frame")
    m.name = m.top.findNode("name")
    m.mask = m.top.findNode("mask")
    m.capsHolder = m.top.findNode("capsHolder")
    m.art = m.top.findNode("art")
    m.shade = m.top.findNode("shade")
    m.cw = m.top.findNode("cw")
    m.badgeBg = m.top.findNode("badgeBg")
    m.badge = m.top.findNode("badge")
    m.kicker = m.top.findNode("kicker")
    m.cardTitle = m.top.findNode("cardTitle")
    m.cardSub = m.top.findNode("cardSub")
    m.track = m.top.findNode("track")
    m.bar = m.top.findNode("bar")
    m.ring = m.top.findNode("ring")
    m.ring.uri = Ring_Uri()
    m.watched = m.top.findNode("watched")
    m.watchedDot = m.top.findNode("watchedDot")
    m.seenRow = false
    m.body = m.top.findNode("body")
    m.focused = false
    m.fxRadius = 22.0
    m.fx = Fx_Attach(m.art, 22.0)
    if m.fx <> invalid
        Fx_Attach(m.shade, 22.0)
        shadeUri = m.shade.uri
        m.shade.uri = ""
        m.shade.uri = shadeUri
        m.body.insertChild(m.art, 2)
        m.body.insertChild(m.shade, 3)
        m.mask.visible = false
    end if
    m.under = m.body.createChild("Label")
    m.under.font = NV_InterFont("Regular", 27)
    m.under.font.size = 22
    m.under.color = "0xC9C9D6FF"
    m.under.maxLines = 1
    m.under.height = 32
    m.under.visible = false
    paintRing()
    m.global.observeField("accent", "paintRing")
    if m.global.hasField("expandShift") then m.global.observeField("expandShift", "applyShift")
    m.badge.font.size = 19
    m.kicker.font.size = 22
    m.cardTitle.font.size = 27
    m.cardSub.font.size = 22
    m.landscape = false
    m.reported = false
    m.art.observeField("loadStatus", "onArtStatus")
end sub

sub onArtStatus()
    m.frame.visible = m.art.loadStatus <> "ready"
    paintFocus()
    if m.art.loadStatus <> "failed" then return
    item = m.top.itemContent
    if item = invalid then return
    if item.hasField("remote") and item.remote <> "" and Left(m.art.uri, 4) <> "http" and m.art.uri <> item.remote
        m.art.uri = item.remote
        return
    end if
    if m.retried <> true and Left(m.art.uri, 4) = "http"
        m.retried = true
        u = m.art.uri
        m.art.uri = ""
        m.art.uri = u
        return
    end if
    if not item.hasField("fallback") then return
    if item.fallback <> "" and m.art.uri <> item.fallback then m.art.uri = item.fallback
end sub

function fieldOf(item as object, name as string) as string
    if not item.hasField(name) then return ""
    v = item.getField(name)
    if v = invalid or GetInterface(v, "ifString") = invalid then return ""
    return v
end function

sub applyShift()
    shift = m.global.expandShift
    if shift <= 0 and m.shifted <> true then return
    dx = 0
    if shift > 0
        item = m.top.itemContent
        row = m.global.expandRow
        if item <> invalid and row <> invalid
            parent = item.getParent()
            if parent <> invalid and parent.isSameNode(row)
                if itemIndex(item, parent) > m.global.expandIndex then dx = shift
            end if
        end if
    end if
    m.body.translation = [dx, 0]
    m.shifted = dx <> 0
end sub

function itemIndex(item as object, parent as object) as integer
    if item.hasField("idx") then return item.idx
    if m.indexOf <> invalid and m.indexOf.isSameNode(item) then return m.indexCache
    idx = -1
    for i = 0 to parent.getChildCount() - 1
        if parent.getChild(i).isSameNode(item)
            idx = i
            exit for
        end if
    end for
    m.indexOf = item
    m.indexCache = idx
    return idx
end function

sub onContent()
    item = m.top.itemContent
    if item = invalid then return
    if m.global.hasField("expandShift") then applyShift()
    if item.hasField("watched") and (m.watchItem = invalid or not item.isSameNode(m.watchItem))
        if m.watchItem <> invalid then m.watchItem.unobserveFieldScoped("watched")
        m.watchItem = item
        item.observeFieldScoped("watched", "onWatched")
    end if
    onWatched()
    m.name.text = item.title
    m.retried = false
    if item.hasField("channelKey") then m.art.loadDisplayMode = "scaleToFit" else m.art.loadDisplayMode = "scaleToZoom"
    m.seeAll = fieldOf(item, "itemType") = "seeall"
    if m.seeAll
        m.art.loadDisplayMode = "scaleToFill"
        m.art.uri = "pkg:/images/seeall.png"
    else
        m.art.uri = item.HDPosterUrl
    end if
    if m.stack <> invalid and not m.seeAll then Stack_Clear()
    isFolder = fieldOf(item, "itemType") = "folder"
    m.body.visible = not item.hasField("heroCard")
    Under_Paint()
    Gif_Update(m.focused)
    if m.seeAll
        m.frame.visible = m.art.loadStatus <> "ready"
        m.cw.visible = false
        m.name.visible = false
        m.shade.visible = false
        Stack_Paint(item)
    else if isFolder
        hide = item.hasField("hideTitle") and item.hideTitle = true
        m.cw.visible = false
        m.shade.visible = not hide
        m.name.visible = not hide
        m.name.maxLines = 1
        m.name.vertAlign = "bottom"
        m.name.color = "0xFFFFFFFF"
        m.name.translation = [12, m.top.height - 62]
        m.name.height = 50
        m.frame.visible = m.art.loadStatus <> "ready"
    else if m.landscape
        m.name.visible = false
        m.shade.visible = true
        m.cw.visible = true
        layoutCard(item)
    else
        m.name.visible = true
        m.name.maxLines = 5
        m.name.vertAlign = "center"
        m.name.color = "0xC9C9D6FF"
        m.name.translation = [14, 14]
        m.name.height = m.top.height - 28
        m.shade.visible = false
        m.cw.visible = false
    end if
    if item.hasField("channelKey") and m.top.width > 0
        m.art.translation = [40, 16]
        m.art.width = m.top.width - 80
        m.art.height = m.top.height - 78
        m.frame.visible = true
        m.shade.visible = false
        m.name.visible = true
        m.name.color = "0xF2F2F7FF"
        m.name.translation = [14, m.top.height - 58]
        m.name.height = 48
    else if m.top.width > 0
        m.art.translation = [0, 0]
        m.art.width = m.top.width
        m.art.height = m.top.height
    end if
    progress = 0.0
    if item.hasField("progress") then progress = item.progress
    if progress > 0.01
        m.track.visible = true
        m.bar.visible = true
        accent = "0x7C4DFFFF"
        if m.global.hasField("accent") then accent = m.global.accent
        m.bar.color = accent
        if progress > 1 then progress = 1
        m.bar.width = m.track.width * progress
    else
        m.track.visible = false
        m.bar.visible = false
    end if
    paintFocus()
end sub

' O contorno fica por cima, dentro dos limites do poster: o traço do proprio Effect sai por fora
' e a lista o corta. A foto com foco recua 1 para nao aparecer atras do traço.
sub paintFocus()
    item = m.top.itemContent
    if item = invalid then return
    if m.seeAll = true and m.stack <> invalid
        if m.focused then m.go.uri = "pkg:/images/seeall_go_focus.png" else m.go.uri = "pkg:/images/seeall_go.png"
    end if
    m.ring.visible = m.focused
    w = m.top.width
    h = m.top.height
    if m.fx = invalid or w <= 0 or h <= 0 then return
    channel = item.hasField("channelKey")
    radius = 22.0
    if channel then radius = 0.0
    if m.fxRadius <> radius
        m.fxRadius = radius
        m.fx.borderRadius = [radius]
    end if
    if channel then return
    inset = 0
    if m.ring.visible then inset = 1
    for each n in [m.art, m.shade]
        n.translation = [inset, inset]
        n.width = w - inset * 2
        n.height = h - inset * 2
    end for
end sub

' Cartao "Ver tudo": tres posteres da fileira empilhados, o texto e um botao redondo.
sub Stack_Build()
    m.stack = m.body.createChild("Group")
    m.stackArts = []
    for each spec in [[87, 36, 93, 138, 0.55], [54, 27, 102, 153, 0.8], [18, 21, 111, 165, 1.0]]
        k = spec[2] / 111.0
        shadow = m.stack.createChild("Poster")
        shadow.uri = "pkg:/images/seeall_shadow.png"
        shadow.width = 135 * k
        shadow.height = 189 * k
        shadow.translation = [spec[0] - 12 * k, spec[1] - 12 * k]
        shadow.visible = false
        p = m.stack.createChild("Poster")
        Fx_Attach(p, 12.0 * k)
        p.translation = [spec[0], spec[1]]
        p.width = spec[2]
        p.height = spec[3]
        p.loadWidth = 111
        p.loadHeight = 165
        p.loadDisplayMode = "scaleToZoom"
        p.opacity = spec[4]
        m.stackArts.Push({ art: p, shadow: shadow })
    end for
    m.more = m.stack.createChild("Label")
    m.more.font = NV_InterFont("Bold", 26)
    m.more.color = "0xFFFFFFFF"
    m.more.maxLines = 1
    m.more.vertAlign = "center"
    m.go = m.stack.createChild("Poster")
    m.go.width = 42
    m.go.height = 42
    m.go.uri = "pkg:/images/seeall_go.png"
    ' O contorno do foco continua por cima de tudo.
    m.body.appendChild(m.ring)
end sub

sub Stack_Clear()
    m.stack.visible = false
    for each s in m.stackArts
        if s.art.uri <> "" then s.art.uri = ""
        s.shadow.visible = false
    end for
end sub

sub Stack_Paint(item as object)
    if m.stack = invalid then Stack_Build()
    m.stack.visible = true
    w = m.top.width
    h = m.top.height
    if w <= 0 or h <= 0 then return
    arts = []
    if item.hasField("arts") and type(item.arts) = "roArray" then arts = item.arts
    ' A lista vai do fundo para a frente; o primeiro poster fica na frente.
    for i = 0 to 2
        s = m.stackArts[2 - i]
        url = ""
        if i < arts.Count() then url = arts[i]
        if s.art.uri <> url then s.art.uri = url
        s.shadow.visible = url <> ""
    end for
    m.more.text = item.title
    if w > h
        x = 198
        y = 51
        goAt = [198, 105]
        room = w - 216
        m.go.visible = true
    else
        x = 18
        y = h - 72
        if w = h then y = h - 51
        goAt = [w - 60, y - 3]
        ' Em idiomas com texto longo, o texto usa a linha toda e o botao some.
        m.more.width = 0
        m.go.visible = m.more.boundingRect().width <= w - 84
        room = w - 36
    end if
    m.go.translation = goAt
    m.more.translation = [x, y]
    m.more.height = 36
    if m.go.visible and w <= h then m.more.width = w - 84 else m.more.width = room
end sub

sub layoutCard(item as object)
    w = m.top.width
    h = m.top.height
    if w <= 0 or h <= 0 then return
    pad = 22
    badge = fieldOf(item, "badge")
    m.badge.text = badge
    m.badgeBg.visible = badge <> ""
    m.badge.visible = badge <> ""
    if badge <> ""
        m.badge.width = 0
        m.badge.height = 0
        bw = m.badge.boundingRect().width
        if bw <= 0 then bw = Len(badge) * 10
        bw = bw + 30
        if bw > w - 32 then bw = w - 32
        m.badgeBg.width = bw
        m.badgeBg.height = 40
        m.badgeBg.translation = [w - 15 - bw, 15]
        m.badge.width = bw
        m.badge.height = 40
        m.badge.translation = [w - 15 - bw, 15]
    end if
    kicker = fieldOf(item, "kicker")
    subText = fieldOf(item, "subtitle")
    m.kicker.text = kicker
    m.cardTitle.text = item.title
    m.cardSub.text = subText
    m.kicker.visible = kicker <> ""
    m.cardSub.visible = subText <> ""
    textW = w - pad * 2
    m.kicker.width = textW
    m.cardTitle.width = textW
    m.cardSub.width = textW
    y = h - pad
    if subText <> ""
        y = y - 30
        m.cardSub.translation = [pad, y]
    end if
    y = y - 38
    m.cardTitle.translation = [pad, y]
    if kicker <> ""
        y = y - 30
        m.kicker.translation = [pad, y]
    end if
end sub

sub onSize()
    w = m.top.width
    h = m.top.height
    if w <= 0 or h <= 0 then return
    m.landscape = w > h
    Under_Paint()
    m.frame.width = w
    m.frame.height = h
    if m.landscape
        m.mask.maskUri = "pkg:/images/mask_landscape.png"
    else if w = h
        m.mask.maskUri = "pkg:/images/mask_square.png"
    else
        m.mask.maskUri = "pkg:/images/mask_poster.png"
    end if
    Mask_Apply(m.mask, w, h)
    Mask_Caps(m.capsHolder, w, h, 22, "0x0C0C0FFF")
    m.ring.width = w + Ring_Pad()
    m.ring.height = h + Ring_Pad() * 2
    m.art.width = w
    m.art.height = h
    m.art.loadWidth = Int(w * 1.60 + 0.5)
    m.art.loadHeight = Int(h * 1.60 + 0.5)
    m.shade.width = w
    m.shade.height = h
    m.shade.translation = [0, 0]
    m.name.width = w - 28
    m.name.height = h - 28
    if m.landscape
        m.track.width = w - 40
        m.track.height = 6
        m.track.color = "0x0000004D"
        m.track.translation = [20, h - 14]
        m.bar.height = 6
        m.bar.translation = [20, h - 14]
    else
        m.track.width = w - 24
        m.track.height = 6
        m.track.color = "0xFFFFFF40"
        m.track.translation = [12, h - 14]
        m.bar.height = 6
        m.bar.translation = [12, h - 14]
    end if
    onContent()
end sub

sub paintRing()
    if m.global.hasField("accent")
        m.ring.blendColor = m.global.accent
        m.watchedDot.blendColor = m.global.accent
    end if
end sub

sub Gif_Update(focused as boolean)
    item = m.top.itemContent
    url = ""
    if focused and item <> invalid and not item.hasField("heroCard") then url = fieldOf(item, "gif")
    if url <> "" and LCase(Left(url, 4)) <> "http" then url = ""
    if not m.global.hasField("gifCard") then return
    if url <> ""
        if m.gifSent = url then return
        m.gifSent = url
        m.global.gifUrl = url
        m.global.gifCard = m.top
    else if m.gifSent <> invalid
        m.gifSent = invalid
        card = m.global.gifCard
        if card <> invalid and card.isSameNode(m.top)
            m.global.gifUrl = ""
            m.global.gifCard = invalid
        end if
    end if
end sub

sub onWatched()
    item = m.top.itemContent
    show = false
    if item <> invalid and item.hasField("watched") then show = item.watched = true
    m.watched.visible = show and not m.landscape
    m.watched.translation = [m.top.width - 44, 10]
end sub

sub onItemFocus()
    if m.top.focusPercent > 0.001 then m.gotPercent = true
    item = m.top.itemHasFocus
    if m.gotPercent = true then item = m.top.focusPercent > 0.5
    focused = item and m.top.rowHasFocus and m.top.rowListHasFocus
    if not m.seenRow and (m.top.rowHasFocus or m.top.rowListHasFocus) then m.seenRow = true
    if not m.seenRow then focused = item and Host_Focused()
    if focused <> m.focused
        m.focused = focused
        paintFocus()
    end if
    Gif_Update(focused and (m.gotPercent <> true or m.top.focusPercent > 0.95))
    if focused = m.reported then return
    m.reported = focused
    if focused and not m.landscape and m.global.hasField("focusCard") then m.global.focusCard = m.top
end sub

function Host_Focused() as boolean
    if m.host = invalid
        node = m.top.getParent()
        while node <> invalid
            if node.subtype() = "RowList"
                m.host = node
                exit while
            end if
            node = node.getParent()
        end while
    end if
    if m.host = invalid then return true
    return m.host.isInFocusChain()
end function

sub Under_Paint()
    if m.under = invalid then return
    item = m.top.itemContent
    show = false
    if item <> invalid and not m.landscape
        kind = fieldOf(item, "itemType")
        parent = item.getParent()
        show = kind <> "folder" and kind <> "seeall" and parent <> invalid and parent.hasField("labels") and parent.labels = true
    end if
    m.under.visible = show
    if not show then return
    m.under.text = item.title
    m.under.width = m.top.width
    m.under.translation = [2, m.top.height + 10]
end sub
