sub init()
    m.backdrop = m.top.findNode("backdrop")
    m.solid = m.top.findNode("solid")
    m.fadeLeft = m.top.findNode("fadeLeft")
    m.fadeBottom = m.top.findNode("fadeBottom")
    m.floor = m.top.findNode("floor")
    m.logo = m.top.findNode("logo")
    m.title = m.top.findNode("title")
    m.imdb = m.top.findNode("imdb")
    m.metaRow = m.top.findNode("metaRow")
    m.rating = m.top.findNode("rating")
    m.metaLine = m.top.findNode("metaLine")
    m.description = m.top.findNode("description")
    m.ratingsRow = m.top.findNode("ratingsRow")
    m.dotRow = m.top.findNode("dotRow")
    m.solidOn = true
    m.floorOn = true
    m.descBase = { y: 392, lines: 3, height: 130 }
    m.video = m.top.findNode("video")
    m.video.observeField("state", "onVideoState")
    m.title.font.size = 64
    m.normalTitleFont = m.title.font
    m.normalMetaFont = m.metaLine.font
    m.normalRatingFont = m.rating.font
    m.normalDescFont = m.description.font
    m.homeTitleFont = Hero_Font(54, "Bold")
    m.homeMetaFont = Hero_Font(21, "Medium")
    m.homeRatingFont = Hero_Font(21, "Medium")
    m.homeDescFont = Hero_Font(22, "Regular")
    m.logoMaxW = 620
    m.homeStyleApplied = false
    m.logo.observeField("loadStatus", "onLogoStatus")
    ' Home only: give original title art a bounded chance before showing text.
    m.logoGraceKey = ""
    m.logoGraceExpired = true
    m.logoClock = CreateObject("roTimespan")
    m.logoWait = m.top.createChild("Timer")
    m.logoWait.repeat = false
    m.logoWait.duration = 1.2
    m.logoWait.observeField("fire", "onLogoWait")
    m.bgNext = m.top.createChild("Poster")
    m.bgNext.width = 1
    m.bgNext.height = 1
    m.bgNext.opacity = 0.01
    m.bgNext.loadWidth = 1920
    m.bgNext.loadHeight = 1080
    m.bgNext.loadDisplayMode = "scaleToZoom"
    m.bgNext.observeField("loadStatus", "onBgNext")
    m.bgWant = ""
    m.bgWait = m.top.createChild("Timer")
    m.bgWait.duration = 0.7
    m.bgWait.repeat = false
    m.bgWait.observeField("fire", "onBgWait")
    m.local = {}
    m.pending = {}
    m.cacheJobs = []
    m.lastLogo = ""
    m.lastLogoFallback = ""
    m.logoFallback = ""
    m.lastBg = ""
    m.lastBgFallback = ""
    m.bgFallback = ""
    m.boxTop = 120
    m.boxHeight = 180
    m.full = false
    m.soft = false
    m.kicker = invalid
end sub

' Capa de pasta no lugar do fundo: carregada pequena (fica desfocada) e mais escura.
sub Hero_Size(node as object, soft as boolean)
    w = 1920
    h = 1080
    if soft
        w = 320
        h = 180
    end if
    if node.loadWidth = w then return
    node.uri = ""
    node.loadWidth = w
    node.loadHeight = h
end sub

sub Hero_Swap(uri as string)
    Hero_Size(m.backdrop, m.soft)
    m.backdrop.uri = uri
    if m.top.fullscreen then return
    if m.soft
        m.backdrop.opacity = 0.6
    else if m.top.bare
        m.backdrop.opacity = 0.55
    else
        m.backdrop.opacity = 1
    end if
end sub

sub Hero_Kicker(text as string)
    if m.kicker = invalid
        if text = "" then return
        m.kicker = m.top.createChild("Label")
        m.kicker.font = Hero_Font(22, "Medium")
        m.kicker.color = "0xF3F2EF90"
        m.kickerProbe = CreateObject("roSGNode", "Label")
        m.kickerProbe.font = Hero_Font(54, "Bold")
    end if
    m.kicker.text = text
    m.kicker.visible = text <> ""
    m.kicker.opacity = 1
    if m.top.bare then m.kicker.opacity = 0
    if text = "" then return
    m.kickerProbe.text = m.title.text
    y = m.title.translation[1] + m.title.height - 104
    if m.kickerProbe.boundingRect().width > m.title.width then y = y - 64
    if textOf(m.top.data.logo) <> "" then y = m.boxTop - 34
    m.kicker.translation = [160, y]
end sub

sub layout()
    useHome = m.top.homeRefined and not m.top.fullscreen and not m.top.bare
    Hero_HomeTypography(useHome)
    if m.top.fullscreen and m.top.detailRefined
        Hero_DetailLayout()
        return
    end if
    if m.top.fullscreen
        m.backdrop.translation = [0, 0]
        m.backdrop.width = 1920
        m.backdrop.height = 1080
        m.solid.visible = false
        m.fadeLeft.translation = [0, 0]
        m.fadeLeft.width = 1400
        m.fadeLeft.height = 1080
        m.fadeBottom.translation = [0, 600]
        m.fadeBottom.height = 480
        m.floor.visible = false
        m.boxTop = 200
        m.boxHeight = 200
        m.logo.translation = [160, 200]
        m.logo.height = 200
        m.title.translation = [160, 250]
        m.top.findNode("metaRow").translation = [160, 440]
        m.description.translation = [160, 504]
        m.description.maxLines = 4
        m.description.height = 170
        m.descBase = { y: 504, lines: 4, height: 170 }
        Hero_Ratings(m.lastRatings)
        return
    end if
    m.fadeBottom.height = 346
    m.boxTop = 120
    m.boxHeight = 180
    m.title.translation = [160, 150]
    m.title.height = 150
    m.metaRow.translation = [160, 330]
    m.descBase = { y: 392, lines: 3, height: 130 }
    m.backdrop.opacity = 1
    m.solidOn = true
    m.floorOn = true
    if m.top.bare
        m.backdrop.translation = [700, 0]
        m.backdrop.width = 1220
        m.backdrop.height = 686
        m.backdrop.opacity = 0.55
        m.fadeLeft.translation = [700, 0]
        m.fadeLeft.width = 900
        m.fadeLeft.height = 686
        m.fadeBottom.translation = [0, 380]
        m.fadeBottom.height = 306
        m.floor.translation = [0, 684]
        m.floor.height = 396
        m.solidOn = false
    else if m.top.wide
        m.backdrop.translation = [0, 0]
        m.backdrop.width = 1920
        m.backdrop.height = 1080
        m.fadeLeft.translation = [0, 0]
        m.fadeLeft.width = 1300
        m.fadeLeft.height = 1080
        m.fadeBottom.translation = [0, 560]
        m.fadeBottom.height = 520
        m.solidOn = false
        m.floorOn = false
    else
        m.backdrop.translation = [560, 0]
        m.backdrop.width = 1360
        m.backdrop.height = 765
        m.fadeLeft.translation = [560, 0]
        m.fadeLeft.width = 760
        m.fadeLeft.height = 765
        m.fadeBottom.translation = [0, 420]
        m.floor.translation = [0, 764]
        m.floor.height = 316
    end if
    if useHome
        ' Compact copy block: keep the existing Home rows and focus geometry.
        m.boxTop = 110
        m.boxHeight = 180
        m.title.translation = [160, 138]
        m.title.height = 152
        m.metaRow.translation = [160, 312]
        m.descBase = { y: 360, lines: 4, height: 150 }
        if m.top.wide
            ' Legacy full-screen gradient, widened for the Roku navigation rail.
            m.fadeLeft.width = 1440
            m.fadeBottom.translation = [0, 691]
            m.fadeBottom.height = 389
            m.fadeLeft.uri = "pkg:/images/home_veil_left_full.png"
        else
            m.fadeLeft.uri = "pkg:/images/home_veil_left_strip.png"
            m.fadeBottom.translation = [0, 520]
            m.fadeBottom.height = 246
        end if
        m.fadeBottom.uri = "pkg:/images/home_veil_bottom.png"
    end if
    m.solid.visible = m.solidOn and not m.top.immersive
    m.floor.visible = m.floorOn and not m.top.immersive
    text = 1.0
    if m.top.bare then text = 0.0
    for each node in [m.logo, m.title, m.metaRow, m.description, m.ratingsRow, m.dotRow]
        node.opacity = text
    end for
    if m.kicker <> invalid then m.kicker.opacity = text
    if Bool_Of(m.soft, false) and m.lastBg = m.backdrop.uri and not m.top.bare then m.backdrop.opacity = 0.6
    m.logo.translation = [160, m.boxTop]
    m.logo.width = m.logoMaxW
    m.logo.height = m.boxHeight
    Hero_VideoBox()
    Hero_Ratings(m.lastRatings)
    onLogoStatus()
end sub

function Hero_Font(size as integer, weight as string) as object
    f = CreateObject("roSGNode", "Font")
    f.uri = "pkg:/fonts/InterDisplay-" + weight + ".ttf"
    f.size = size
    return f
end function

sub Hero_HomeTypography(useHome as boolean)
    if useHome = m.homeStyleApplied then return
    m.homeStyleApplied = useHome
    if useHome
        ' Legacy Inter Display faces; Home only (layout.h and text.c).
        m.title.font = m.homeTitleFont
        m.title.width = 790
        m.metaLine.font = m.homeMetaFont
        m.metaLine.width = 760
        m.rating.font = m.homeRatingFont
        m.description.font = m.homeDescFont
        m.description.width = 760
        m.description.lineSpacing = 3
        m.description.color = "0xF5F5F5FF"
        m.metaLine.color = "0xEEEEEEFF"
        m.imdb.height = 30
        m.logoMaxW = 590
    else
        m.title.font = m.normalTitleFont
        m.title.width = 1000
        m.metaLine.font = m.normalMetaFont
        m.metaLine.width = 0
        m.rating.font = m.normalRatingFont
        m.description.font = m.normalDescFont
        m.description.width = 940
        m.description.lineSpacing = 4
        m.description.color = "0xD4D4DCFF"
        m.metaLine.color = "0xC9C9D4FF"
        m.imdb.height = 38
        m.logoMaxW = 620
        m.fadeLeft.uri = "pkg:/images/grad_left.png"
        m.fadeBottom.uri = "pkg:/images/grad_bottom.png"
    end if
    if m.rating.text <> ""
        if useHome
            m.imdb.width = 66
            m.metaRow.itemSpacings = [10]
        else
            m.imdb.width = 84
            m.metaRow.itemSpacings = [14]
        end if
    end if
end sub

sub Hero_Ratings(list as dynamic)
    m.lastRatings = list
    m.ratingsRow.removeChildrenIndex(m.ratingsRow.getChildCount(), 0)
    base = m.descBase
    hasImdb = false
    if m.top.detailRefined
        m.ratingsRow.visible = false
        m.hideImdb = false
        m.description.translation = [120, base.y]
        m.description.height = base.height
        m.description.maxLines = base.lines
        return
    end if
    if type(list) = "roArray" and list.Count() > 0
        for each r in list
            pair = m.ratingsRow.createChild("LayoutGroup")
            pair.layoutDirection = "horiz"
            pair.itemSpacings = [10]
            pair.vertAlignment = "center"
            icon = pair.createChild("Poster")
            icon.uri = textOf(r.icon)
            icon.loadDisplayMode = "scaleToFit"
            if textOf(r.source) = "imdb"
                hasImdb = true
                icon.width = 72
                icon.height = 36
            else
                icon.width = 28
                icon.height = 28
            end if
            value = pair.createChild("Label")
            if m.homeStyleApplied
                value.font = m.homeRatingFont
            else
                value.font = NV_InterFont("Regular", 33)
            end if
            value.color = "0xC9C9D4FF"
            value.text = textOf(r.value)
        end for
        m.ratingsRow.visible = true
        m.ratingsRow.translation = [160, base.y]
        m.description.translation = [160, base.y + 58]
        m.description.maxLines = base.lines - 1
        m.description.height = base.height - 40
    else
        m.ratingsRow.visible = false
        m.description.translation = [160, base.y]
        m.description.maxLines = base.lines
        m.description.height = base.height
    end if
    m.hideImdb = hasImdb
end sub

sub render()
    d = m.top.data
    if d = invalid then return
    m.title.text = textOf(d.title)
    m.soft = d.soft = true
    Hero_Kicker(textOf(d.kicker))
    Hero_LogoRender(d)
    Hero_Ratings(d.ratings)
    rating = textOf(d.rating)
    if m.hideImdb then rating = ""
    m.imdb.visible = rating <> ""
    m.rating.visible = rating <> ""
    ' Invisivel, o selo ainda ocupava lugar na linha; sem nota ele sai do grupo.
    inRow = m.metaRow.getChildCount() > 1
    if rating <> "" and not inRow
        m.metaRow.insertChild(m.imdb, 0)
        m.metaRow.insertChild(m.rating, 1)
    else if rating = "" and inRow
        m.metaRow.removeChild(m.imdb)
        m.metaRow.removeChild(m.rating)
    end if
    if rating <> ""
        if m.homeStyleApplied or m.top.detailRefined
            m.metaRow.itemSpacings = [10]
            m.imdb.width = 66
        else
            m.metaRow.itemSpacings = [14]
            m.imdb.width = 84
        end if
    else
        m.metaRow.itemSpacings = [0]
    end if
    m.rating.text = rating
    m.metaLine.text = textOf(d.metaLine)
    m.description.text = textOf(d.description)
    bg = localOf(Img_Sized(textOf(d.background), "w1280"))
    altBg = localOf(Img_Sized(textOf(d.backgroundFallback), "w1280"))
    if altBg = bg then altBg = ""
    if bg = m.lastBg and altBg = m.lastBgFallback then return
    m.lastBg = bg
    m.lastBgFallback = altBg
    m.bgFallback = altBg
    m.bgWait.control = "stop"
    m.bgWant = bg
    Hero_Size(m.bgNext, m.soft)
    if bg = ""
        m.bgWant = ""
        m.backdrop.uri = ""
    else if bg = m.backdrop.uri
        m.bgWant = ""
    else
        if m.bgNext.uri = bg and m.bgNext.loadStatus = "ready"
            Hero_Swap(bg)
            m.bgWant = ""
        else
            m.bgNext.uri = bg
            m.bgWait.control = "start"
        end if
    end if
end sub

sub onBgWait()
    if m.bgWant = "" then return
    ' Never publish a failed or unfinished texture as the selected backdrop.
    if m.bgNext.uri = m.bgWant and m.bgNext.loadStatus = "ready"
        Hero_Swap(m.bgWant)
        m.bgWant = ""
    else
        m.backdrop.uri = ""
    end if
end sub

sub onPreload()
    list = m.top.preload
    if type(list) <> "roArray" then return
    urls = []
    for each entry in list
        url = textOf(entry.url)
        if url <> ""
            if entry.kind = "logo" then url = Img_Sized(url, "w500") else url = Img_Sized(url, "w1280")
            if Left(url, 4) = "http" and not m.local.DoesExist(url) and not m.pending.DoesExist(url)
                m.pending[url] = true
                urls.Push(url)
            end if
        end if
    end for
    if urls.Count() = 0 then return
    if m.cacheJobs.Count() >= 3
        old = m.cacheJobs.Shift()
        old.cancel = true
    end if
    task = CreateObject("roSGNode", "PosterCacheTask")
    task.quick = true
    task.urls = urls
    task.observeField("result", "onCacheDone")
    task.control = "RUN"
    m.cacheJobs.Push(task)
end sub

sub onCacheDone(event as object)
    task = event.getRoSGNode()
    for i = 0 to m.cacheJobs.Count() - 1
        if m.cacheJobs[i].isSameNode(task)
            m.cacheJobs.Delete(i)
            exit for
        end if
    end for
    for each url in task.urls
        m.pending.Delete(url)
    end for
    found = task.result
    if type(found) <> "roAssociativeArray" then return
    for each k in found
        m.local[k] = found[k]
    end for
    if m.local.Count() > 400 then m.local = found
end sub

function Hero_Local(url as dynamic) as string
    u = Str_Of(url)
    if u <> "" and m.local.DoesExist(u) then return m.local[u]
    return ""
end function

function localOf(url as string) as string
    if url <> "" and m.local.DoesExist(url) then return m.local[url]
    return url
end function

sub onBgNext()
    status = m.bgNext.loadStatus
    if m.bgWant = "" or m.bgNext.uri <> m.bgWant then return
    if status = "ready"
        m.bgWait.control = "stop"
        Hero_Swap(m.bgWant)
        m.bgWant = ""
    else if status = "failed"
        if m.bgFallback <> "" and m.bgFallback <> m.bgWant
            m.bgWant = m.bgFallback
            m.bgFallback = ""
            m.bgNext.uri = m.bgWant
        else
            m.bgWait.control = "stop"
            m.bgWant = ""
            m.backdrop.uri = ""
        end if
    end if
end sub

sub Hero_LogoRender(d as object)
    key = textOf(d.logoGraceKey)
    if key = ""
        leavingGrace = m.logoGraceKey <> ""
        m.logoGraceKey = ""
        m.logoGraceExpired = true
        m.logoWait.control = "stop"
        logo = localOf(Img_Sized(textOf(d.logo), "w500"))
        alternate = localOf(Img_Sized(textOf(d.logoFallback), "w500"))
        if alternate = logo then alternate = ""
        if leavingGrace or logo <> m.lastLogo or alternate <> m.lastLogoFallback
            m.lastLogo = logo
            m.lastLogoFallback = alternate
            m.logoFallback = alternate
            m.logo.visible = false
            m.title.visible = true
            if logo <> ""
                m.logo.width = m.logoMaxW
                m.logo.height = m.boxHeight
                if m.logo.uri = logo
                    onLogoStatus()
                else
                    m.logo.uri = logo
                end if
            else
                m.logo.uri = ""
            end if
        end if
        return
    end if

    ' Stable identity, not a URL or a metadata refresh, owns the deadline.
    newTitle = key <> m.logoGraceKey
    preferred = Bool_Of(d.logoLocalized, false)
    if Bool_Of(d.logoTextOnly, false)
        m.logoGraceKey = key
        m.logoGraceExpired = true
        m.logoWait.control = "stop"
        m.lastLogo = ""
        m.lastLogoFallback = ""
        m.logoFallback = ""
        m.logo.visible = false
        m.logo.uri = ""
        m.title.visible = true
        return
    end if
    if newTitle
        m.logoWait.control = "stop"
        m.logoGraceKey = key
        m.logoGraceExpired = false
        m.logoClock.Mark()
        m.logo.visible = false
        m.title.visible = false
        m.logoWait.duration = 1.2
        m.logoWait.control = "start"
    else if m.logo.visible and m.logo.loadStatus = "ready"
        ' Ordinary metadata must not replace a usable image. Only a resolved
        ' language-specific artwork may supersede the first-loaded logo.
        if not preferred or Img_Sized(textOf(d.logo), "w500") = m.lastLogo then return
    end if

    ' Compare source URLs, not the cache path, to avoid a needless reload.
    logo = Img_Sized(textOf(d.logo), "w500")
    alternate = Img_Sized(textOf(d.logoFallback), "w500")
    if alternate = logo then alternate = ""
    if newTitle or logo <> m.lastLogo
        m.lastLogo = logo
        m.lastLogoFallback = alternate
        m.logoFallback = localOf(alternate)
        m.logo.visible = false
        m.title.visible = m.logoGraceExpired
        m.logo.width = m.logoMaxW
        m.logo.height = m.boxHeight
        uri = localOf(logo)
        if uri = "" and m.logoFallback <> ""
            uri = m.logoFallback
            m.logoFallback = ""
        end if
        if m.logo.uri = uri
            if uri <> "" then onLogoStatus()
        else
            m.logo.uri = uri
        end if
    else if alternate <> m.lastLogoFallback
        m.lastLogoFallback = alternate
        m.logoFallback = localOf(alternate)
        if m.logo.uri = "" or m.logo.loadStatus = "failed"
            if m.logoFallback <> "" and m.logoFallback <> m.logo.uri
                uri = m.logoFallback
                m.logoFallback = ""
                m.logo.uri = uri
            end if
        end if
    end if
end sub

sub onLogoWait()
    if m.logoGraceKey = "" or m.logoGraceExpired then return
    ' A queued fire from an earlier focus cannot expire the new title early.
    elapsed = m.logoClock.TotalMilliseconds()
    if elapsed < 1200
        m.logoWait.control = "stop"
        m.logoWait.duration = (1200 - elapsed) / 1000.0
        m.logoWait.control = "start"
        return
    end if
    m.logoGraceExpired = true
    if not m.logo.visible then m.title.visible = true
end sub

sub onLogoStatus()
    status = m.logo.loadStatus
    if status = "ready" and m.logo.uri <> ""
        bw = m.logo.bitmapWidth
        bh = m.logo.bitmapHeight
        if bw > 0 and bh > 0
            maxH = m.boxHeight
            if not m.homeStyleApplied and not m.top.detailRefined and bw < bh * 1.6 then maxH = Int(m.boxHeight * 1.35)
            scale = m.logoMaxW / bw
            if bh * scale > maxH then scale = maxH / bh
            m.logo.width = Int(bw * scale)
            m.logo.height = Int(bh * scale)
            x = 160
            if m.top.detailRefined then x = 120
            m.logo.translation = [x, m.boxTop + m.boxHeight - m.logo.height]
        end if
        m.logo.visible = true
        m.title.visible = false
        m.logoGraceExpired = true
        m.logoWait.control = "stop"
    else if status = "failed"
        m.logo.visible = false
        m.title.visible = (m.logoGraceKey = "") or m.logoGraceExpired
        if m.logoFallback <> "" and m.logoFallback <> m.logo.uri
            alternate = m.logoFallback
            m.logoFallback = ""
            m.logo.uri = alternate
        end if
    end if
end sub

function textOf(v as dynamic) as string
    if v = invalid then return ""
    if GetInterface(v, "ifString") <> invalid then return v
    return ""
end function

sub onTrailer()
    t = m.top.trailer
    if t = invalid or Str_Of(t.url) = ""
        m.wantVideo = false
        m.video.control = "stop"
        m.video.visible = false
        m.backdrop.visible = not m.top.videoMode
        Hero_Immersive(false)
        return
    end if
    m.wantVideo = true
    m.full = Bool_Of(t.full, false)
    Hero_VideoBox()
    m.video.mute = m.top.muted
    m.video.content = Trailer_Content(t)
    m.video.control = "play"
end sub

sub onVideoState()
    state = m.video.state
    if state = "playing" and not Bool_Of(m.wantVideo, false)
        m.video.control = "stop"
        return
    end if
    if state = "playing"
        m.video.visible = true
        m.backdrop.visible = false
        if m.full then Hero_Immersive(true)
    else if state = "finished" or state = "error" or state = "stopped"
        m.video.visible = false
        m.backdrop.visible = not m.top.videoMode
        Hero_Immersive(false)
    end if
end sub

sub Hero_VideoBox()
    m.video.translation = m.backdrop.translation
    m.video.width = m.backdrop.width
    m.video.height = m.backdrop.height
end sub

sub Hero_Immersive(on as boolean)
    if on = m.top.immersive then return
    if on
        m.video.translation = [0, 0]
        m.video.width = 1920
        m.video.height = 1080
    else
        Hero_VideoBox()
    end if
    m.solid.visible = not on and not m.top.fullscreen and m.solidOn
    m.floor.visible = not on and not m.top.fullscreen and m.floorOn
    m.fadeLeft.visible = not on
    m.fadeBottom.visible = not on
    m.metaRow.visible = not on
    m.description.visible = not on
    m.ratingsRow.visible = not on and m.ratingsRow.getChildCount() > 0
    m.top.immersive = on
end sub

sub onVideoMode()
    m.backdrop.visible = not m.top.videoMode
end sub

sub onDots()
    d = m.top.dots
    count = 0
    index = 0
    if type(d) = "roAssociativeArray"
        if d.count <> invalid then count = d.count
        if d.index <> invalid then index = d.index
    end if
    if count < 2 then count = 0
    while m.dotRow.getChildCount() > count
        m.dotRow.removeChildIndex(m.dotRow.getChildCount() - 1)
    end while
    while m.dotRow.getChildCount() < count
        dot = m.dotRow.createChild("Poster")
        dot.uri = "pkg:/images/c/d20.png"
        dot.width = 12
        dot.height = 12
    end while
    for i = 0 to count - 1
        dot = m.dotRow.getChild(i)
        if i = index then dot.blendColor = "0xFFFFFFFF" else dot.blendColor = "0xFFFFFF59"
    end for
end sub

sub Hero_DetailLayout()
    m.backdrop.translation = [0, 0]
    m.backdrop.width = 1920
    m.backdrop.height = 1080
    m.solid.visible = false
    m.floor.visible = false
    m.fadeLeft.translation = [0, 0]
    m.fadeLeft.width = 1280
    m.fadeLeft.height = 1080
    m.fadeLeft.uri = "pkg:/images/det_veil_left.png"
    m.fadeBottom.translation = [0, 400]
    m.fadeBottom.width = 1920
    m.fadeBottom.height = 680
    m.fadeBottom.uri = "pkg:/images/det_veil_bottom.png"
    m.boxTop = 475 - m.top.detailShift
    m.boxHeight = 240
    m.logoMaxW = 560
    m.logo.translation = [120, m.boxTop]
    m.logo.width = m.logoMaxW
    m.logo.height = m.boxHeight
    m.title.translation = [120, 545 - m.top.detailShift]
    m.title.width = 1000
    m.title.height = 170
    m.title.font = Hero_Font(58, "Bold")
    m.metaLine.font = Hero_Font(25, "Medium")
    m.metaLine.width = 1390
    m.rating.font = Hero_Font(25, "Medium")
    m.imdb.height = 30
    m.description.font = Hero_Font(28, "Regular")
    m.description.width = 1050
    m.description.color = "0xF5F5F5FF"
    m.description.lineSpacing = 2
    m.metaRow.translation = [120, 1015]
    m.descBase = { y: 856, lines: 4, height: 148 }
    Hero_Ratings(m.lastRatings)
    onLogoStatus()
end sub
