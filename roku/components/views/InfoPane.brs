' Fundo com a arte do titulo em foco (carregada pequena, por isso fica desfocada),
' informacoes soltas a direita e relogio de vidro. Usado em Descobrir e nas colecoes.
sub init()
    m.back = m.top.findNode("ipBack")
    m.nextArt = m.top.findNode("ipNext")
    m.logo = m.top.findNode("ipLogo")
    m.title = m.top.findNode("ipTitle")
    m.imdb = m.top.findNode("ipImdb")
    m.rating = m.top.findNode("ipRating")
    m.meta = m.top.findNode("ipMeta")
    m.desc = m.top.findNode("ipDesc")
    m.clock = m.top.findNode("ipClock")
    m.clockTimer = m.top.findNode("ipClockTimer")
    m.wait = m.top.findNode("ipWait")
    m.want = ""
    m.spare = ""
    m.logo.observeField("loadStatus", "layout")
    m.nextArt.observeField("loadStatus", "onNextArt")
    m.wait.observeField("fire", "onWait")
    m.clockTimer.observeField("fire", "tick")
end sub

function textIn(d as object, name as string) as string
    v = d[name]
    if v = invalid or GetInterface(v, "ifString") = invalid then return ""
    return v
end function

function fitLine(text as string) as string
    if m.probe = invalid
        m.probe = CreateObject("roSGNode", "Label")
        m.probe.font = m.meta.font
    end if
    for turn = 1 to 3
        m.probe.text = text
        if m.probe.boundingRect().width <= 488 then return text
        parts = text.Split("·")
        for i = 0 to parts.Count() - 1
            names = parts[i].Split(", ")
            if names.Count() > 1
                names.Pop()
                parts[i] = names.Join(", ") + "  "
                if i = parts.Count() - 1 then parts[i] = names.Join(", ")
                exit for
            end if
        end for
        text = parts.Join("·")
    end for
    return text
end function

sub onActive()
    if m.top.active
        tick()
        m.clockTimer.control = "start"
        render()
    else
        m.clockTimer.control = "stop"
        m.wait.control = "stop"
        m.want = ""
        m.back.uri = ""
        m.nextArt.uri = ""
        m.logo.uri = ""
    end if
end sub

sub onHint()
    m.top.findNode("ipHint").text = m.top.hint
end sub

sub tick()
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    m.clock.text = Right("0" + dt.GetHours().ToStr(), 2) + ":" + Right("0" + dt.GetMinutes().ToStr(), 2)
end sub

sub render()
    if not m.top.active then return
    d = m.top.data
    if d = invalid then d = {}
    m.title.text = textIn(d, "title")
    m.rating.text = textIn(d, "rating")
    m.meta.text = fitLine(textIn(d, "metaLine"))
    m.desc.text = textIn(d, "description")
    logo = textIn(d, "logo")
    if m.logo.uri <> logo then m.logo.uri = logo
    layout()
    art = textIn(d, "background")
    m.spare = textIn(d, "backgroundFallback")
    if art = m.want then return
    m.want = art
    m.wait.control = "stop"
    m.wait.control = "start"
end sub

' So busca o fundo quando o foco para, para nao pesar enquanto a pessoa anda na grade.
sub onWait()
    if m.want = ""
        m.back.uri = ""
    else if m.want <> m.back.uri
        if m.nextArt.uri = m.want then onNextArt() else m.nextArt.uri = m.want
    end if
end sub

sub onNextArt()
    if m.nextArt.uri = "" or m.nextArt.uri <> m.want then return
    if m.nextArt.loadStatus = "ready"
        m.back.uri = m.want
    else if m.nextArt.loadStatus = "failed"
        m.back.uri = ""
        if m.spare <> "" and m.spare <> m.want
            m.want = m.spare
            m.spare = ""
            m.nextArt.uri = m.want
        end if
    end if
end sub

sub layout()
    x = 1330
    y = m.top.topY
    ready = m.logo.uri <> "" and m.logo.loadStatus = "ready"
    m.logo.visible = ready
    m.title.visible = not ready
    if ready
        w = 400
        h = 130
        bw = m.logo.bitmapWidth
        bh = m.logo.bitmapHeight
        if bw > 0 and bh > 0
            h = Int(400 * bh / bw)
            if h > 130
                h = 130
                w = Int(130 * bw / bh)
            end if
        end if
        m.logo.width = w
        m.logo.height = h
        m.logo.translation = [x, y]
        y = y + h + 30
    else if m.title.text <> ""
        m.title.translation = [x, y - 8]
        y = y + Int(m.title.boundingRect().height) + 18
    end if
    rated = m.rating.text <> ""
    m.imdb.visible = rated
    m.rating.visible = rated
    if rated
        m.imdb.translation = [x, y + 2]
        m.rating.translation = [x + 70, y]
        y = y + 40
    end if
    if m.meta.text <> ""
        m.meta.translation = [x, y]
        y = y + Int(m.meta.boundingRect().height) + 20
    end if
    m.desc.translation = [x, y]
end sub
