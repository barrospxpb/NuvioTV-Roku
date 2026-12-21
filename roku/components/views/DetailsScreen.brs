sub init()
    L_Texts(["trailerHint"])
    m.hero = m.top.findNode("detailHeroLocal")
    m.clockLabel = m.top.findNode("clockLabel")
    m.clockGroup = m.top.findNode("detailClock")
    m.clockTimer = m.top.findNode("detailClockTimer")
    m.clockTimer.observeField("fire", "Det_Clock")
    m.wikiId = ""
    m.wikiTask = invalid
    m.wikiResult = invalid
    m.wikiAttempted = false
    m.buttonRow = m.top.findNode("buttonRow")
    m.statusLabel = m.top.findNode("statusLabel")
    m.buttons = []
    m.index = 0
    m.top.observeField("focusedChild", "paint")
    m.video = m.top.findNode("trailerVideo")
    m.trailerHint = m.top.findNode("trailerHint")
    m.trailerTimer = m.top.findNode("trailerTimer")
    m.trailerTimer.observeField("fire", "startTrailer")
    m.video.observeField("state", "onTrailerState")
    m.top.observeField("visible", "onVisible")
    m.page = m.top.findNode("detailScrollPage")
    m.detailHeader = m.top.findNode("detailScrollHeader")
    m.detailTransition = m.top.findNode("detailScrollTimer")
    m.detailTransition.observeField("fire", "Det_TransitionTick")
    m.detailTransitionClock = CreateObject("roTimespan")
    m.detailTransitionActive = false
    m.detailScrollTarget = 0
    m.lower = m.top.findNode("lower")
    m.zone = "buttons"
    m.forceKeep = false
    m.sections = []
    m.sectionIndex = 0
    m.seasonIndex = 0
    m.epIndex = 0
    m.castIndex = 0
    m.tabIndex = 0
    m.tabNodes = []
    m.tabs = []
    m.orgNodes = []
    m.orgIndex = 0
    m.seasonNodes = []
    m.epNodes = []
    m.castNodes = []
    m.epGroup = invalid
    m.castGroup = invalid
    m.layoutInfo = { seasonsY: -1, episodesY: -1, castY: -1 }
    m.opts = m.top.findNode("epOpts")
    m.optIndex = 0
    m.optActions = []
end sub

sub onTrailer()
    stopTrailer()
    t = m.top.trailer
    if t = invalid or Str_Of(t.url) = "" then return
    delay = ToInt(t.delay, 7)
    if delay < 1 then delay = 1
    m.trailerTimer.duration = delay
    m.trailerTimer.control = "start"
end sub

sub startTrailer()
    t = m.top.trailer
    if m.zone <> "buttons" then return
    if t = invalid or Str_Of(t.url) = "" or not m.top.visible or not m.top.isInFocusChain() or m.opts.visible then return
    m.wantVideo = true
    m.video.content = Trailer_Content(t)
    m.video.control = "play"
end sub

sub onTrailerState()
    state = m.video.state
    if state = "playing" and (not Bool_Of(m.wantVideo, false) or not m.top.visible)
        m.video.control = "stop"
        return
    end if
    if state = "playing"
        m.video.visible = true
        m.hero.videoMode = true
        m.hero.visible = false
        m.lower.visible = false
        m.buttonRow.visible = false
        m.statusLabel.visible = false
        m.clockGroup.visible = false
        m.trailerHint.visible = true
        m.top.trailerPlaying = true
    else if state = "finished" or state = "error" or state = "stopped"
        endTrailer()
    end if
end sub

sub stopTrailer()
    m.trailerTimer.control = "stop"
    m.wantVideo = false
    m.video.control = "stop"
    endTrailer()
end sub

sub endTrailer()
    m.video.visible = false
    m.hero.videoMode = false
    m.hero.visible = true
    m.lower.visible = true
    m.buttonRow.visible = true
    m.statusLabel.visible = m.zone = "buttons"
    m.trailerHint.visible = false
    m.clockGroup.visible = true
    m.top.trailerPlaying = false
end sub

sub onVisible()
    if not m.top.visible
        stopTrailer()
        m.clockTimer.control = "stop"
        ' Complete an interrupted visual transition without changing the selected row.
        if m.detailTransition <> invalid then Det_Transition(m.detailScrollTarget, true)
    else
        Det_Clock()
        m.clockTimer.control = "start"
    end if
end sub

sub onFocusIndex()
    m.index = m.top.focusIndex
    m.zone = "buttons"
    paintLower()
    paint()
end sub

sub render()
    d = m.top.data
    if d = invalid then return
    id = Str_Of(d.imdb)
    if id <> m.wikiId
        m.wikiId = id
        m.wikiTask = invalid
        m.wikiResult = invalid
        m.wikiAttempted = false
    end if
    m.hero.data = d
    if Str_Of(m.top.status) = "" then m.statusLabel.text = Str_Of(d.detailStatus)
end sub

sub onExtra()
    ex = m.top.extra
    oldZone = m.zone
    oldSection = ""
    saved = {}
    keep = false
    if ex <> invalid then keep = Bool_Of(ex.keep, false)
    if m.forceKeep = true then keep = true
    if keep
        for each sec in m.sections
            saved[sec.id] = sec.index
        end for
        if m.sectionIndex < m.sections.Count() then oldSection = m.sections[m.sectionIndex].id
    else
        m.epIndex = 0
        m.zone = "buttons"
    end if
    m.lower.removeChildrenIndex(m.lower.getChildCount(), 0)
    m.sections = []
    m.sectionIndex = 0
    m.seasonNodes = []
    m.epNodes = []
    m.castNodes = []
    m.orgNodes = []
    m.chips = invalid
    m.epGroup = invalid
    m.castGroup = invalid
    m.layoutInfo = { seasonsY: -1, episodesY: -1 }
    if ex = invalid
        if not keep then Det_Transition(0, true)
        return
    end if
    if ex.Count() = 0
        m.seasonIndex = 0
        m.epIndex = 0
        m.zone = "buttons"
        Det_Transition(0, true)
        return
    end if
    y = 0
    seasons = ex.seasons
    if type(seasons) = "roArray" and seasons.Count() > 0
        if ex.seasonIndex <> invalid and not keep then m.seasonIndex = ex.seasonIndex
        if m.seasonIndex < 0 or m.seasonIndex >= seasons.Count() then m.seasonIndex = 0
        Det_Head(L("Temporadas"), y)
        y = y + 55
        m.layoutInfo.seasonsY = y
        chips = m.lower.createChild("Group")
        chips.translation = [120, y]
        x = 0
        for i = 0 to seasons.Count() - 1
            g = chips.createChild("Group")
            g.translation = [x, 0]
            label = Str_Of(seasons[i].label)
            w = Len(label) * 14 + 50
            if w < 145 then w = 145
            bg = Det_Glass(g, 0, 0, w, 58)
            lbl = Det_Label(g, label, 0, 0, w, 58, 25, "Medium")
            lbl.horizAlign = "center"
            lbl.vertAlign = "center"
            m.seasonNodes.Push({ bg: bg, label: lbl, x: x, w: w })
            x = x + w + 15
        end for
        m.chips = chips
        m.chipOff = 0
        y = y + 85
        m.layoutInfo.episodesY = y
        m.epGroup = m.lower.createChild("Group")
        m.epGroup.translation = [120, y]
        buildEpisodes()
        if m.epIndex < 0 or m.epIndex >= m.epNodes.Count() then m.epIndex = 0
        y = y + 490
        y = Det_Progress(ex, y)
    end if
    y = Det_Ratings(y)
    if m.seasonNodes.Count() > 0 then y = Det_EpisodeRatings(y)
    y = Det_Row("cast", L("Reparto"), ex.cast, y, 220, 260, saved)
    y = Det_Row("more", L("Recomendaciones"), ex.moreLike, y, 230, 390, saved)
    if type(ex.collection) = "roAssociativeArray"
        title = Str_Of(ex.collection.name)
        if title = "" then title = L("Colección")
        y = Det_Row("coll", title, ex.collection.items, y, 230, 390, saved)
    end if
    if Bool_Of(m.top.trailerAvailable, false) then y = Det_Trailer(y)
    y = Det_Row("comments", L("Lo que dicen · Trakt"), ex.comments, y, 500, 330, saved)
    y = Det_Orgs(ex, y, saved)
    if ex.Count() > 0 then y = Det_Production(ex, y)
    m.endY = y + 50
    if keep
        for each sec in m.sections
            if sec.id <> "progress" and saved.DoesExist(sec.id)
                idx = ToInt(saved[sec.id], 0)
                if idx >= 0 and idx < sec.nodes.Count() then sec.index = idx
            end if
        end for
    end if
    if keep and oldZone = "section" and oldSection <> ""
        m.zone = "buttons"
        for i = 0 to m.sections.Count() - 1
            if m.sections[i].id = oldSection
                m.sectionIndex = i
                m.zone = "section"
                exit for
            end if
        end for
    end if
    if m.zone = "seasons" and m.seasonNodes.Count() = 0 then m.zone = "buttons"
    if m.zone = "episodes" and m.epNodes.Count() = 0 then m.zone = "buttons"
    paintLower()
    paint()
end sub

sub buildEpisodes()
    if m.epGroup = invalid then return
    m.epGroup.removeChildrenIndex(m.epGroup.getChildCount(), 0)
    m.epNodes = []
    seasons = m.top.extra.seasons
    eps = seasons[m.seasonIndex].episodes
    if type(eps) <> "roArray" then eps = []
    accent = "0xD3D3D4FF"
    hide = Bool_Of(m.top.extra.hideSpoilers, false)
    for i = 0 to eps.Count() - 1
        e = eps[i]
        spoil = hide and Ep_Spoiler(e)
        g = m.epGroup.createChild("Group")
        g.translation = [i * 478, 0]
        frame = g.createChild("Poster")
        frame.uri = "pkg:/images/card.9.png"
        frame.width = 448
        frame.height = 252
        frame.blendColor = "0x1E1E22FF"
        mask = g.createChild("MaskGroup")
        mask.maskUri = "pkg:/images/mask_landscape.png"
        Mask_Apply(mask, 448, 252)
        pic = mask.createChild("Poster")
        pic.width = 448
        pic.height = 252
        pic.loadWidth = 448
        pic.loadHeight = 252
        pic.loadDisplayMode = "scaleToZoom"
        thumbUrl = Ep_Thumb(e, spoil, 448, 252)
        Mask_Caps(g, 448, 252, 22, "0x0C0C0FFF")
        ring = g.createChild("Poster")
        ring.uri = "pkg:/images/iring.9.png"
        ring.width = 448
        ring.height = 252
        ring.translation = [0, 0]
        ring.blendColor = accent
        ring.visible = false
        progress = 0.0
        if e.progress <> invalid then progress = e.progress
        if progress > 0.01
            track = g.createChild("Rectangle")
            track.translation = [16, 232]
            track.width = 416
            track.height = 6
            track.color = "0xFFFFFF40"
            bar = g.createChild("Rectangle")
            bar.translation = [16, 232]
            if progress > 1 then progress = 1
            bar.width = Int(416 * progress)
            bar.height = 6
            bar.color = accent
        end if
        if e.watched = true
            dot = g.createChild("Poster")
            dot.uri = "pkg:/images/c/d38.png"
            dot.width = 38
            dot.height = 38
            dot.blendColor = accent
            dot.translation = [398, 12]
            chk = g.createChild("Poster")
            chk.uri = "pkg:/images/s/ic_check_s_26.png"
            chk.width = 26
            chk.height = 26
            chk.blendColor = "0x0D0D0DFF"
            chk.translation = [404, 18]
        end if
        badge = Det_Glass(g, 12, 12, 118, 35)
        badgeLabel = Det_Label(g, Str_Of(e.code), 12, 12, 118, 35, 20, "Bold")
        badgeLabel.horizAlign = "center"
        badgeLabel.vertAlign = "center"
        t = g.createChild("Label")
        t.font = NV_InterFont("Bold", 33)
        t.font.size = 28
        t.color = "0xFFFFFFFF"
        t.translation = [0, 270]
        t.width = 448
        t.text = Str_Of(e.name)
        d = g.createChild("Label")
        d.font = NV_InterFont("Regular", 27)
        d.font.size = 22
        d.color = "0xE0E0E6FF"
        d.translation = [0, 310]
        d.width = 448
        d.height = 96
        d.wrap = true
        d.maxLines = 3
        d.text = Ep_Overview(e, spoil)
        infoX = 0
        if Str_Of(e.rating) <> ""
            star = g.createChild("Poster")
            star.uri = "pkg:/images/ic_star.png"
            star.width = 20
            star.height = 20
            star.blendColor = "0xF5C518FF"
            star.translation = [0, 417]
            rate = g.createChild("Label")
            rate.font = NV_InterFont("Bold", 27)
            rate.font.size = 21
            rate.color = "0xE6E6E6FF"
            rate.translation = [26, 416]
            rate.text = Str_Of(e.rating)
            infoX = 26 + Int(rate.boundingRect().width) + 14
        end if
        info = g.createChild("Label")
        info.font = NV_InterFont("Regular", 27)
        info.font.size = 21
        info.color = "0xD2D2DAFF"
        info.translation = [infoX, 416]
        info.width = 448 - infoX
        info.text = Str_Of(e.meta)
        m.epNodes.Push({ ring: ring, id: Str_Of(e.id), art: pic, url: thumbUrl })
    end for
    if m.epIndex >= m.epNodes.Count() then m.epIndex = 0
end sub

sub Cast_Node(c as object, i as integer)
    g = m.castGroup.createChild("Group")
    g.translation = [i * 220, 0]
    backing = Det_Glass(g, 0, 0, 194, 244)
    ring = g.createChild("Poster")
    ring.uri = "pkg:/images/iring.9.png"
    ring.width = 194
    ring.height = 244
    ring.blendColor = "0xD3D3D4FF"
    face = g.createChild("Group")
    face.translation = [22, 10]
    ring.visible = false
    disc = face.createChild("Poster")
    disc.uri = "pkg:/images/c/d150.png"
    disc.width = 150
    disc.height = 150
    disc.blendColor = "0x262626FF"
    initial = face.createChild("Label")
    initial.font = NV_InterFont("Bold", 45)
    initial.font.size = 54
    initial.width = 150
    initial.height = 150
    initial.horizAlign = "center"
    initial.vertAlign = "center"
    initial.color = "0x9E9E9EFF"
    initial.text = UCase(Left(Str_Of(c.name), 1))
    pic = invalid
    if Str_Of(c.photo) <> ""
        if Mask_On()
            mask = face.createChild("MaskGroup")
            mask.maskUri = "pkg:/images/c/d150.png"
            Mask_Apply(mask, 150, 150)
            pic = mask.createChild("Poster")
        else
            pic = face.createChild("Poster")
        end if
        pic.width = 150
        pic.height = 150
        pic.loadWidth = 150
        pic.loadHeight = 225
        pic.loadDisplayMode = "scaleToZoom"
        if not Mask_On()
            cut = face.createChild("Poster")
            cut.uri = "pkg:/images/c/cut150.png"
            cut.width = 150
            cut.height = 150
            cut.blendColor = "0x323233FF"
        end if
    end if
    nm = g.createChild("Label")
    nm.font = NV_InterFont("Bold", 33)
    nm.font.size = 24
    nm.color = "0xFFFFFFFF"
    nm.translation = [7, 165]
    nm.width = 180
    nm.horizAlign = "center"
    nm.text = Str_Of(c.name)
    rl = g.createChild("Label")
    rl.font = NV_InterFont("Regular", 27)
    rl.font.size = 21
    rl.color = "0x9E9E9EFF"
    rl.translation = [7, 199]
    rl.width = 180
    rl.horizAlign = "center"
    rl.text = Str_Of(c.role)
    m.castNodes.Push({ ring: ring, art: pic, url: Str_Of(c.photo) })
end sub

sub Poster_Node(it as object, i as integer)
    g = m.castGroup.createChild("Group")
    g.translation = [i * 230, 0]
    mask = g.createChild("MaskGroup")
    mask.maskUri = "pkg:/images/mask_poster.png"
    Mask_Apply(mask, 200, 300)
    base = mask.createChild("Rectangle")
    base.width = 200
    base.height = 300
    base.color = "0x262626FF"
    pic = mask.createChild("Poster")
    pic.width = 200
    pic.height = 300
    pic.loadWidth = 200
    pic.loadHeight = 300
    pic.loadDisplayMode = "scaleToZoom"
    Mask_Caps(g, 200, 300, 18, "0x0C0C0FFF", true)
    ring = g.createChild("Poster")
    ring.uri = "pkg:/images/iring.9.png"
    ring.width = 200
    ring.height = 300
    ring.blendColor = "0xD3D3D4FF"
    ring.visible = false
    nm = g.createChild("Label")
    nm.font = NV_InterFont("Bold", 33)
    nm.font.size = 22
    nm.color = "0xFFFFFFFF"
    nm.translation = [0, 314]
    nm.width = 200
    nm.text = Str_Of(it.name)
    yr = g.createChild("Label")
    yr.font = NV_InterFont("Regular", 27)
    yr.font.size = 20
    yr.color = "0x9E9E9EFF"
    yr.translation = [0, 346]
    yr.width = 200
    yr.text = Str_Of(it.year)
    m.castNodes.Push({ ring: ring, art: pic, url: Str_Of(it.poster) })
end sub

sub paintLower()
    Seasons_Scroll()
    for i = 0 to m.seasonNodes.Count() - 1
        n = m.seasonNodes[i]
        n.bg.uri = "pkg:/images/det_glass.9.png"
        if i = m.seasonIndex then n.bg.uri = "pkg:/images/det_active.9.png"
        if m.zone = "seasons" and i = m.seasonIndex then n.bg.uri = "pkg:/images/det_focus.9.png"
        n.label.color = "0xFFFFFFFF"
    end for
    for i = 0 to m.epNodes.Count() - 1
        m.epNodes[i].ring.visible = m.zone = "episodes" and i = m.epIndex
    end for
    if m.epGroup <> invalid
        first = m.epIndex - 2
        if first < 0 then first = 0
        m.epGroup.translation = [120 - first * 478, m.layoutInfo.episodesY]
    end if
    for si = 0 to m.sections.Count() - 1
        sec = m.sections[si]
        for i = 0 to sec.nodes.Count() - 1
            sec.nodes[i].ring.visible = m.zone = "section" and si = m.sectionIndex and i = sec.index
        end for
        if sec.step > 0
            first = sec.index - Int(1680 / sec.step) + 1
            if first < 0 then first = 0
            sec.group.translation = [120 - first * sec.step, sec.group.translation[1]]
        end if
    end for
    target = 0
    if m.zone = "seasons"
        target = -(Det_LowerY() + m.layoutInfo.seasonsY - 160)
    else if m.zone = "episodes"
        target = -(Det_LowerY() + m.layoutInfo.episodesY - 230)
    else if m.zone = "section" and m.sectionIndex < m.sections.Count()
        target = -(Det_LowerY() + m.sections[m.sectionIndex].y - 115)
    end if
    Det_Transition(target, false)
    if m.epGroup <> invalid
        epY = Det_LowerY() + m.layoutInfo.episodesY + target
        Det_ArtWindow(m.epNodes, m.epIndex, 5, epY < 1250 and epY > -600)
    end if
    for each sec in m.sections
        inRange = Det_LowerY() + sec.y + target < 1250 and Det_LowerY() + sec.y + target > -600
        if sec.step > 0 then Det_ArtWindow(sec.nodes, sec.index, Int(1680 / sec.step) + 2, inRange)
    end for
    if m.zone = "section" and m.sectionIndex < m.sections.Count()
        if m.sections[m.sectionIndex].id = "production" then Det_WikiStart()
    end if
    m.statusLabel.visible = m.zone = "buttons" and not m.top.trailerPlaying
end sub

sub Det_Transition(target as integer, immediate as boolean)
    ' The hero stays full-screen; only the lower layer moves.
    previousTarget = m.detailScrollTarget
    if target = previousTarget and not immediate
        if not m.detailTransitionActive then Det_TransitionFinish()
        return
    end if
    m.detailScrollTarget = target
    m.detailTransition.control = "stop"
    m.detailTransitionActive = false
    ' Preserve the existing instant navigation between lower sections.
    if immediate or not m.top.visible or (previousTarget <> 0 and target <> 0)
        Det_TransitionFinish()
        return
    end if
    ' Reverse from the actual current position and alpha on rapid key presses.
    m.detailFromY = m.page.translation[1]
    m.detailFromAlpha = m.detailHeader.opacity
    m.detailToAlpha = 0.0
    if target = 0 then m.detailToAlpha = 1.0
    m.detailHeader.visible = true
    m.detailTransitionClock.Mark()
    m.detailTransitionActive = true
    m.detailTransition.control = "start"
end sub

sub Det_TransitionTick()
    if not m.detailTransitionActive then return
    elapsed = m.detailTransitionClock.TotalMilliseconds()
    if not m.top.visible or elapsed >= 240
        Det_TransitionFinish()
        return
    end if
    fraction = elapsed / 240.0
    eased = 1.0 - (1.0 - fraction) * (1.0 - fraction)
    y = m.detailFromY + (m.detailScrollTarget - m.detailFromY) * eased
    alpha = m.detailFromAlpha + (m.detailToAlpha - m.detailFromAlpha) * eased
    m.page.translation = [0.0, y]
    m.detailHeader.opacity = alpha
end sub

sub Det_TransitionFinish()
    m.detailTransitionActive = false
    m.detailTransition.control = "stop"
    m.page.translation = [0, m.detailScrollTarget]
    if m.detailScrollTarget = 0
        m.detailHeader.opacity = 1.0
        m.detailHeader.visible = true
    else
        ' Explicitly remove every hero child from rendering, including late artwork.
        m.detailHeader.opacity = 0.0
        m.detailHeader.visible = false
    end if
end sub

sub Seasons_Scroll()
    if m.chips = invalid or m.seasonNodes.Count() = 0 then return
    if m.seasonIndex < 0 or m.seasonIndex >= m.seasonNodes.Count() then return
    view = 1600
    off = ToInt(m.chipOff, 0)
    n = m.seasonNodes[m.seasonIndex]
    if n.x + n.w - off > view then off = n.x + n.w - view
    if n.x < off then off = n.x
    if off < 0 then off = 0
    m.chipOff = off
    m.chips.translation = [120 - off, m.chips.translation[1]]
end sub

function lowerKey(key as string) as boolean
    if key = "back"
        m.zone = "buttons"
    else if m.zone = "seasons"
        if key = "left" and m.seasonIndex > 0
            m.seasonIndex = m.seasonIndex - 1
            Det_SeasonChanged()
        else if key = "right" and m.seasonIndex < m.seasonNodes.Count() - 1
            m.seasonIndex = m.seasonIndex + 1
            Det_SeasonChanged()
        else if key = "down" or key = "OK"
            if m.epNodes.Count() > 0
                m.zone = "episodes"
            else if m.sections.Count() > 0
                m.zone = "section"
                m.sectionIndex = 0
            end if
        else if key = "up"
            m.zone = "buttons"
        end if
    else if m.zone = "episodes"
        if key = "left" and m.epIndex > 0
            m.epIndex = m.epIndex - 1
        else if key = "right" and m.epIndex < m.epNodes.Count() - 1
            m.epIndex = m.epIndex + 1
        else if key = "up"
            m.zone = "seasons"
        else if key = "down" and m.sections.Count() > 0
            m.zone = "section"
            m.sectionIndex = 0
        else if key = "OK" and m.epNodes.Count() > 0
            stopTrailer()
            m.top.selected = "ep:" + m.epNodes[m.epIndex].id
        else if key = "options"
            stopTrailer()
            Opts_Open()
            return true
        end if
    else if m.zone = "section" and m.sectionIndex < m.sections.Count()
        sec = m.sections[m.sectionIndex]
        if key = "left" and sec.index > 0
            sec.index = sec.index - 1
        else if key = "right" and sec.index < sec.nodes.Count() - 1
            sec.index = sec.index + 1
        else if key = "up"
            if m.sectionIndex > 0
                m.sectionIndex = m.sectionIndex - 1
            else if m.epNodes.Count() > 0
                m.zone = "episodes"
            else if m.seasonNodes.Count() > 0
                m.zone = "seasons"
            else
                m.zone = "buttons"
            end if
        else if key = "down" and m.sectionIndex < m.sections.Count() - 1
            m.sectionIndex = m.sectionIndex + 1
        else if key = "OK" and sec.nodes.Count() > 0
            stopTrailer()
            if sec.id = "progress"
                m.seasonIndex = sec.index
                Det_SeasonChanged()
                m.zone = "seasons"
            else if sec.id = "episodeRatings"
                m.epIndex = sec.index
                m.zone = "episodes"
            else if sec.id = "trailer"
                m.top.selected = "trailer"
            else if sec.id <> "ratings" and sec.id <> "production"
                m.top.selected = sec.nodes[sec.index].action
            end if
        end if
    end if
    paintLower()
    paint()
    return true
end function

sub onStatus()
    m.statusLabel.text = m.top.status
    if m.top.status = "" and m.top.data <> invalid then m.statusLabel.text = Str_Of(m.top.data.detailStatus)
end sub

sub buildButtons()
    m.buttonRow.removeChildrenIndex(m.buttonRow.getChildCount(), 0)
    m.buttons = []
    defs = m.top.buttons
    if defs = invalid then defs = []
    for each d in defs
        g = m.buttonRow.createChild("Group")
        pill = g.createChild("Poster")
        pill.uri = "pkg:/images/det_action_graphite.9.png"
        pill.height = 66
        icon = g.createChild("Poster")
        icon.uri = d.icon.Replace("/images/", "/images/s/").Replace(".png", "_36.png")
        icon.width = 32
        icon.height = 32
        icon.translation = [20, 17]
        label = g.createChild("Label")
        label.font = NV_InterFont("Medium", 25)
        label.text = d.label
        label.translation = [64, 0]
        label.height = 66
        label.vertAlign = "center"
        width = Int(label.boundingRect().width) + 86
        estimate = Len(d.label) * 14 + 86
        if width < estimate then width = estimate
        if d.label = ""
            width = 66
            icon.translation = [17, 17]
        end if
        pill.width = width
        if d.id = "play" and d.progress <> invalid and d.progress > 0 then Det_Bar(g, 20, 54, width - 40, d.progress, "0xD3D3D4FF")
        m.buttons.Push({ id: d.id, pill: pill, icon: icon, label: label, group: g, width: width, line: 0 })
    end for
    Buttons_Place()
    if m.index >= m.buttons.Count() then m.index = 0
    paint()
end sub

function Det_LowerY() as integer
    if m.lowerY = invalid then return 1080
    return m.lowerY
end function

sub Buttons_Place()
    limit = 1680
    x = 0
    line = 0
    lineX = [0, 0]
    for each b in m.buttons
        if line = 0 and x > 0 and x + b.width > limit then line = 1
        b.line = line
        b.group.translation = [lineX[line], line * 72]
        lineX[line] = lineX[line] + b.width + 12
        x = lineX[0]
    end for
    m.lowerY = 1080
    m.lower.translation = [0, m.lowerY]
    m.statusLabel.translation = [120, 730 - line * 72]
    m.buttonRow.translation = [120, 774 - line * 72]
    m.hero.detailShift = line * 72
end sub

sub paint()
    focused = m.top.isInFocusChain() and m.zone = "buttons"
    for i = 0 to m.buttons.Count() - 1
        b = m.buttons[i]
        if focused and i = m.index
            b.pill.uri = "pkg:/images/det_action_silver.9.png"
            b.icon.blendColor = "0xFFFFFFFF"
            b.label.color = "0xFFFFFFFF"
        else
            b.pill.uri = "pkg:/images/det_action_graphite.9.png"
            b.icon.blendColor = "0xFFFFFFFF"
            b.label.color = "0xFFFFFFFF"
        end if
    end for
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if m.opts.visible then return Opts_Key(key)
    if m.top.trailerPlaying
        stopTrailer()
        return true
    end if
    if Bool_Of(m.wantVideo, false) then stopTrailer()
    t = m.top.trailer
    if m.zone = "buttons" and t <> invalid and Str_Of(t.url) <> ""
        m.trailerTimer.control = "stop"
        m.trailerTimer.control = "start"
    end if
    if m.zone <> "buttons" then return lowerKey(key)
    if key = "down" and m.buttons.Count() > 0 and m.buttons[m.index].line = 0
        for i = 0 to m.buttons.Count() - 1
            if m.buttons[i].line = 1
                m.index = i
                paint()
                return true
            end if
        end for
    end if
    if key = "up" and m.buttons.Count() > 0 and m.buttons[m.index].line = 1
        m.index = 0
        paint()
        return true
    end if
    if key = "down"
        m.trailerTimer.control = "stop"
        if m.seasonNodes.Count() > 0
            m.zone = "seasons"
        else if m.sections.Count() > 0
            m.zone = "section"
            m.sectionIndex = 0
        else
            return true
        end if
        paintLower()
        paint()
        return true
    end if
    if key = "left"
        if m.index > 0 then m.index = m.index - 1
        paint()
        return true
    else if key = "right"
        if m.index < m.buttons.Count() - 1 then m.index = m.index + 1
        paint()
        return true
    else if key = "OK"
        if m.buttons.Count() > 0
            id = m.buttons[m.index].id
            if id <> "library" then stopTrailer()
            m.top.selected = id
        end if
        return true
    else if key = "options"
        if m.buttons.Count() > 0 and (m.buttons[m.index].id = "play" or m.buttons[m.index].id = "restart")
            stopTrailer()
            m.top.selected = "manual"
        end if
        return true
    else if key = "back"
        if m.top.trailerPlaying
            stopTrailer()
            return true
        end if
        stopTrailer()
        m.top.back = true
        return true
    end if
    return key = "up" or key = "down"
end function


function Opts_Episode() as dynamic
    seasons = m.top.extra.seasons
    if type(seasons) <> "roArray" or m.seasonIndex >= seasons.Count() then return invalid
    eps = seasons[m.seasonIndex].episodes
    if type(eps) <> "roArray" or m.epIndex >= eps.Count() then return invalid
    return eps[m.epIndex]
end function

sub Opts_Open()
    if Opts_Episode() = invalid then return
    m.optIndex = 0
    Opts_Build()
    m.opts.visible = true
end sub

sub Opts_Close()
    m.opts.visible = false
    m.opts.removeChildrenIndex(m.opts.getChildCount(), 0)
    paintLower()
end sub

sub Opts_Build()
    e = Opts_Episode()
    if e = invalid then return
    seasons = m.top.extra.seasons
    eps = seasons[m.seasonIndex].episodes
    allSeen = true
    for each x in eps
        if x.watched <> true then allSeen = false
    end for
    acts = []
    if e.watched = true
        acts.Push({ id: "unwatched", icon: "ic_unwatched", label: L("Marcar como no visto") })
    else
        acts.Push({ id: "watched", icon: "ic_watched", label: L("Marcar como visto") })
    end if
    if allSeen
        acts.Push({ id: "seasonoff", icon: "ic_episodes", label: L("Marcar temporada como no vista") })
    else
        acts.Push({ id: "seasonon", icon: "ic_episodes", label: L("Marcar temporada como vista") })
    end if
    if m.epIndex > 0 then acts.Push({ id: "prev", icon: "ic_check", label: L("Marcar anteriores de esta temporada como vistos") })
    if m.top.extra.rateEp = true
        if ToInt(e.mine, 0) > 0
            acts.Push({ id: "rate", icon: "ic_star", label: L("Tu calificación") + "  " + ToInt(e.mine, 0).ToStr() + "/10" })
        else
            acts.Push({ id: "rate", icon: "ic_star", label: L("Calificar episodio") })
        end if
    end if
    acts.Push({ id: "play", icon: "ic_play", label: L("Reproducir") })
    acts.Push({ id: "manual", icon: "ic_sources", label: L("Reproducir manualmente") })
    if e.progress <> invalid and e.progress > 0.01 then acts.Push({ id: "restart", icon: "ic_replay", label: L("Desde el inicio") })
    m.optActions = acts
    if m.optIndex >= acts.Count() then m.optIndex = acts.Count() - 1
    o = m.opts
    o.removeChildrenIndex(o.getChildCount(), 0)
    bg = o.createChild("Rectangle")
    bg.width = 1920
    bg.height = 1080
    bg.color = "0x0C0C0FFF"
    art = o.createChild("Poster")
    art.width = 1920
    art.height = 1080
    art.loadWidth = 1280
    art.loadHeight = 720
    art.loadDisplayMode = "scaleToZoom"
    spoil = Bool_Of(m.top.extra.hideSpoilers, false) and Ep_Spoiler(e)
    art.uri = Ep_Thumb(e, spoil, 1280, 720)
    left = o.createChild("Poster")
    left.width = 1500
    left.height = 1080
    left.loadDisplayMode = "scaleToFill"
    left.uri = "pkg:/images/grad_left.png"
    bottom = o.createChild("Poster")
    bottom.width = 1920
    bottom.height = 520
    bottom.translation = [0, 560]
    bottom.loadDisplayMode = "scaleToFill"
    bottom.uri = "pkg:/images/grad_bottom.png"
    side = o.createChild("Rectangle")
    side.width = 640
    side.height = 1080
    side.translation = [1280, 0]
    side.color = "0x0C0C0F99"
    accent = "0xD3D3D4FF"
    code = o.createChild("Label")
    code.font = NV_InterFont("Bold", 36)
    code.font.size = 32
    code.color = accent
    code.translation = [120, 380]
    code.width = 1000
    sn = ToInt(e.s, -1)
    head = Str_Of(e.code)
    if sn >= 0 then head = "S" + sn.ToStr() + " " + head
    if Str_Of(e.rating) <> ""
        src = Str_Of(e.ratingSrc)
        if src = "" then src = "IMDb"
        head = head + "     " + src + " " + Str_Of(e.rating)
    end if
    code.text = head
    title = o.createChild("Label")
    title.font = NV_InterFont("Bold", 45)
    title.font.size = 64
    title.color = "0xFFFFFFFF"
    title.translation = [120, 430]
    title.width = 1060
    title.wrap = true
    title.maxLines = 2
    title.text = Str_Of(e.name)
    th = Int(title.boundingRect().height)
    if th < 80 then th = 80
    info = o.createChild("Label")
    info.font = NV_InterFont("Regular", 33)
    info.font.size = 26
    info.color = "0xB3B3B3FF"
    info.translation = [120, 450 + th]
    info.width = 1060
    info.text = Str_Of(e.meta)
    desc = o.createChild("Label")
    desc.font = NV_InterFont("Regular", 33)
    desc.font.size = 28
    desc.color = "0xE0E0E0FF"
    desc.translation = [120, 500 + th]
    desc.width = 1060
    desc.wrap = true
    desc.maxLines = 7
    desc.lineSpacing = 6
    desc.text = Ep_Overview(e, spoil)
    hint = o.createChild("Label")
    hint.font = NV_InterFont("Regular", 27)
    hint.font.size = 22
    hint.color = "0x8C8C8CFF"
    hint.translation = [120, 1000]
    hint.width = 1060
    hint.text = "<  " + (m.epIndex + 1).ToStr() + " / " + eps.Count().ToStr() + "  >"
    col = o.createChild("Group")
    y0 = 540 - Int(acts.Count() * 92 / 2)
    col.translation = [1340, y0]
    m.optNodes = []
    for i = 0 to acts.Count() - 1
        a = acts[i]
        g = col.createChild("Group")
        g.translation = [0, i * 92]
        pill = g.createChild("Poster")
        pill.uri = "pkg:/images/det_glass.9.png"
        pill.width = 500
        pill.height = 76
        ic = g.createChild("Poster")
        ic.uri = "pkg:/images/s/" + a.icon + "_36.png"
        ic.width = 36
        ic.height = 36
        ic.translation = [28, 20]
        lb = g.createChild("Label")
        lb.font = NV_InterFont("Bold", 33)
        lb.font.size = 26
        lb.translation = [82, 0]
        lb.width = 400
        lb.height = 76
        lb.vertAlign = "center"
        lb.wrap = true
        lb.maxLines = 2
        lb.text = a.label
        m.optNodes.Push({ pill: pill, icon: ic, label: lb })
    end for
    Opts_Paint()
end sub

sub Opts_Paint()
    for i = 0 to m.optNodes.Count() - 1
        n = m.optNodes[i]
        if i = m.optIndex
            n.pill.uri = "pkg:/images/det_focus.9.png"
            n.icon.blendColor = "0xFFFFFFFF"
            n.label.color = "0xFFFFFFFF"
        else
            n.pill.uri = "pkg:/images/det_glass.9.png"
            n.icon.blendColor = "0xFFFFFFFF"
            n.label.color = "0xFFFFFFFF"
        end if
    end for
end sub

function Opts_Key(key as string) as boolean
    if key = "up"
        if m.optIndex > 0 then m.optIndex = m.optIndex - 1
        Opts_Paint()
    else if key = "down"
        if m.optIndex < m.optActions.Count() - 1 then m.optIndex = m.optIndex + 1
        Opts_Paint()
    else if key = "left" or key = "right"
        n = m.epNodes.Count()
        if key = "left" and m.epIndex > 0 then m.epIndex = m.epIndex - 1 else if key = "right" and m.epIndex < n - 1 then m.epIndex = m.epIndex + 1
        Opts_Build()
    else if key = "OK"
        e = Opts_Episode()
        a = m.optActions[m.optIndex]
        Opts_Close()
        if e <> invalid then m.top.selected = "epact:" + a.id + ":" + Str_Of(e.id)
    else if key = "back" or key = "options"
        Opts_Close()
    end if
    return true
end function

sub Comment_Node(c as object, i as integer)
    g = m.castGroup.createChild("Group")
    g.translation = [i * 500, 0]
    bg = g.createChild("Poster")
    bg.uri = "pkg:/images/det_glass.9.png"
    bg.width = 470
    bg.height = 300
    bg.blendColor = "0xFFFFFFFF"
    ring = g.createChild("Poster")
    ring.uri = "pkg:/images/iring.9.png"
    ring.width = 470
    ring.height = 300
    ring.blendColor = "0xD3D3D4FF"
    ring.visible = false
    user = g.createChild("Label")
    user.font = NV_InterFont("Bold", 33)
    user.font.size = 24
    user.color = "0xFFFFFFFF"
    user.translation = [24, 20]
    user.width = 422
    user.text = Str_Of(c.user)
    parts = []
    if ToInt(c.rating, 0) > 0 then parts.Push(ToInt(c.rating, 0).ToStr() + "/10")
    if ToInt(c.likes, 0) > 0 then parts.Push(L("{n} me gusta").Replace("{n}", ToInt(c.likes, 0).ToStr()))
    if Str_Of(c.date) <> "" then parts.Push(Fmt_Date(Str_Of(c.date)))
    if Bool_Of(c.translated, false) then parts.Push(L("Traducido"))
    meta = g.createChild("Label")
    meta.font = NV_InterFont("Regular", 27)
    meta.font.size = 20
    meta.color = "0x9E9E9EFF"
    meta.translation = [24, 56]
    meta.width = 422
    meta.text = parts.Join("  ·  ")
    body = g.createChild("Label")
    body.font = NV_InterFont("Regular", 27)
    body.font.size = 22
    body.color = "0xD6D6E0FF"
    body.translation = [24, 96]
    body.width = 422
    body.height = 180
    body.wrap = true
    body.maxLines = 6
    if Bool_Of(c.spoiler, false)
        body.color = "0x8C8C96FF"
        body.text = L("Este comentario tiene spoilers. Presiona OK para leerlo.")
    else
        body.text = Str_Of(c.text)
    end if
    m.castNodes.Push({ ring: ring })
end sub

function Ep_Spoiler(e as object) as boolean
    if e.watched = true then return false
    if e.progress <> invalid and e.progress > 0.01 then return false
    return true
end function

function Ep_Thumb(e as object, spoil as boolean, w as integer, h as integer) as string
    url = Str_Of(e.thumb)
    if not spoil or url = "" or Left(LCase(url), 4) <> "http" then return url
    return "https://wsrv.nl/?url=" + url.EncodeUriComponent() + "&w=" + w.ToStr() + "&h=" + h.ToStr() + "&fit=cover&blur=24"
end function

function Ep_Overview(e as object, spoil as boolean) as string
    if spoil and Str_Of(e.overview) <> "" then return L("Descripción oculta para evitar spoilers.")
    return Str_Of(e.overview)
end function

function Det_Label(parent as object, value as string, x as integer, y as integer, w as integer, h as integer, size as integer, weight as string) as object
    lb = parent.createChild("Label")
    lb.translation = [x, y]
    lb.width = w
    lb.height = h
    lb.font = NV_InterFont(weight, size)
    lb.color = "0xF4F4F8FF"
    lb.text = value
    return lb
end function

function Det_Glass(parent as object, x as integer, y as integer, w as integer, h as integer) as object
    bg = parent.createChild("Poster")
    bg.uri = "pkg:/images/det_glass.9.png"
    bg.translation = [x, y]
    bg.width = w
    bg.height = h
    return bg
end function

function Det_Ring(parent as object, x as integer, y as integer, w as integer, h as integer) as object
    ring = parent.createChild("Poster")
    ring.uri = "pkg:/images/iring.9.png"
    ring.translation = [x, y]
    ring.width = w
    ring.height = h
    ring.blendColor = "0xD3D3D4FF"
    ring.visible = false
    return ring
end function

sub Det_Head(value as string, y as integer)
    lb = Det_Label(m.lower, value, 120, y, 1680, 50, 33, "Bold")
end sub

function Det_Row(id as string, title as string, items as dynamic, y as integer, spacing as integer, height as integer, saved as object) as integer
    if type(items) <> "roArray" or items.Count() = 0 then return y
    Det_Head(title, y)
    m.castGroup = m.lower.createChild("Group")
    m.castGroup.translation = [120, y + 58]
    m.castNodes = []
    for i = 0 to items.Count() - 1
        if id = "cast"
            Cast_Node(items[i], i)
        else if id = "comments"
            Comment_Node(items[i], i)
        else
            Poster_Node(items[i], i)
        end if
        m.castNodes[i].action = id + ":" + i.ToStr()
    end for
    idx = ToInt(saved[id], 0)
    if idx < 0 or idx >= m.castNodes.Count() then idx = 0
    m.sections.Push({ id: id, group: m.castGroup, nodes: m.castNodes, index: idx, step: spacing, y: y })
    return y + 58 + height + 55
end function

sub Det_SeasonChanged()
    m.epIndex = 0
    m.forceKeep = true
    onExtra()
    m.forceKeep = false
    for each sec in m.sections
        if sec.id = "progress" then sec.index = m.seasonIndex
    end for
end sub

sub Det_Bar(parent as object, x as integer, y as integer, w as integer, frac as float, color as string)
    track = parent.createChild("Rectangle")
    track.translation = [x, y]
    track.width = w
    track.height = 8
    track.color = "0xFFFFFF35"
    if frac > 1 then frac = 1
    if frac > 0
        bar = parent.createChild("Rectangle")
        bar.translation = [x, y]
        bar.width = Int(w * frac)
        bar.height = 8
        bar.color = color
    end if
end sub

function Det_Progress(ex as object, y as integer) as integer
    total = 0
    seen = 0
    complete = 0
    stats = []
    for each season in ex.seasons
        n = 0
        watched = 0
        if type(season.episodes) = "roArray"
            for each ep in season.episodes
                n = n + 1
                if ep.watched = true then watched = watched + 1
            end for
        end if
        total = total + n
        seen = seen + watched
        if n > 0 and n = watched then complete = complete + 1
        stats.Push({ label: Str_Of(season.label), n: n, seen: watched })
    end for
    if total = 0 then return y
    Det_Head(L("Tu progreso"), y)
    group = m.lower.createChild("Group")
    group.translation = [120, y + 58]
    nodes = []
    ' One card per season; horizontal scroll handles long series.
    for i = 0 to stats.Count() - 1
        st = stats[i]
        x = i * 550
        card = group.createChild("Group")
        card.translation = [x, 0]
        bg = Det_Glass(card, 0, 0, 520, 230)
        label = Det_Label(card, st.label, 24, 22, 472, 38, 28, "Bold")
        label = Det_Label(card, st.seen.ToStr() + "/" + st.n.ToStr(), 24, 60, 470, 70, 56, "Bold")
        frac = 0.0
        if st.n > 0 then frac = st.seen / st.n
        Det_Bar(card, 24, 145, 470, frac, "0xD3D3D4FF")
        label = Det_Label(card, L("episodios vistos") + "  ·  " + L("Abrir temporada"), 24, 172, 472, 42, 22, "Regular")
        nodes.Push({ ring: Det_Ring(card, 0, 0, 520, 230) })
    end for
    pct = Int(100 * seen / total + 0.5)
    label = Det_Label(m.lower, pct.ToStr() + "%  ·  " + seen.ToStr() + "/" + total.ToStr() + " " + L("episodios vistos") + "   ·   " + L("Temporadas completas") + ": " + complete.ToStr() + "/" + stats.Count().ToStr(), 120, y + 305, 1680, 40, 25, "Medium")
    m.sections.Push({ id: "progress", group: group, nodes: nodes, index: m.seasonIndex, step: 550, y: y })
    return y + 395
end function

function Det_Ratings(y as integer) as integer
    data = m.top.data
    if type(data) <> "roAssociativeArray" then return y
    ratings = []
    if type(data.ratings) = "roArray"
        for each r in data.ratings
            if type(r) = "roAssociativeArray" then ratings.Push(r)
        end for
    end if
    hasImdb = false
    for each r in ratings
        if LCase(Str_Of(r.source)) = "imdb" then hasImdb = true
    end for
    if not hasImdb and Str_Any(data.rating) <> "" then ratings.Push({ source: "imdb", value: Str_Any(data.rating), icon: "pkg:/images/imdb.png" })
    if ratings.Count() = 0 then return y
    Det_Head(L("Notas"), y)
    group = m.lower.createChild("Group")
    group.translation = [120, y + 58]
    nodes = []
    sumScore = 0.0
    sourceCount = 0
    for each r in ratings
        src = LCase(Str_Of(r.source))
        num = Val(Str_Any(r.value).Replace(",", "."))
        scale = 100.0
        if src = "imdb" or src = "tmdb" then scale = 10.0
        if src = "letterboxd" then scale = 5.0
        if num > 0 and num <= scale
            sumScore = sumScore + 100 * num / scale
            sourceCount = sourceCount + 1
        end if
    end for
    if sourceCount > 0
        score = Int(sumScore / sourceCount + 0.5)
        card = group.createChild("Group")
        bg = Det_Glass(card, 0, 0, 320, 190)
        lb = Det_Label(card, score.ToStr() + " / 100", 20, 22, 280, 78, 54, "Bold")
        lb = Det_Label(card, L("Fuentes de notas") + ": " + sourceCount.ToStr(), 20, 110, 280, 38, 22, "Regular")
        Det_Bar(card, 20, 155, 280, score / 100.0, "0xD3D3D4FF")
        nodes.Push({ ring: Det_Ring(card, 0, 0, 320, 190) })
    end if
    for each r in ratings
        src = LCase(Str_Of(r.source))
        value = Str_Any(r.value)
        num = Val(value.Replace(",", "."))
        if num > 0
            scale = 100.0
            if src = "imdb" or src = "tmdb" then scale = 10.0
            if src = "letterboxd" then scale = 5.0
            if num <= scale
                x = nodes.Count() * 345
                card = group.createChild("Group")
                card.translation = [x, 0]
                bg = Det_Glass(card, 0, 0, 320, 190)
                nm = UCase(src)
                if src = "imdb" then nm = "IMDb"
                label = Det_Label(card, nm, 20, 16, 280, 32, 24, "Medium")
                label = Det_Label(card, value, 20, 55, 280, 70, 55, "Bold")
                color = "0xD3D3D4FF"
                if src = "imdb" then color = "0xF5C518FF"
                Det_Bar(card, 20, 150, 280, num / scale, color)
                nodes.Push({ ring: Det_Ring(card, 0, 0, 320, 190) })
            end if
        end if
    end for
    if nodes.Count() = 0
        group.visible = false
        return y + 60
    end if
    m.sections.Push({ id: "ratings", group: group, nodes: nodes, index: 0, step: 345, y: y })
    return y + 300
end function

function Det_EpisodeRatings(y as integer) as integer
    eps = m.top.extra.seasons[m.seasonIndex].episodes
    if type(eps) <> "roArray" or eps.Count() = 0 then return y
    anyRating = false
    for each ep in eps
        if Val(Str_Of(ep.rating).Replace(",", ".")) > 0 then anyRating = true
    end for
    if not anyRating then return y
    Det_Head(L("Notas por episodio"), y)
    group = m.lower.createChild("Group")
    group.translation = [120, y + 58]
    nodes = []
    for i = 0 to eps.Count() - 1
        ep = eps[i]
        valText = Str_Of(ep.rating)
        score = Val(valText.Replace(",", "."))
        card = group.createChild("Group")
        card.translation = [i * 104, 0]
        bg = Det_Glass(card, 0, 0, 92, 112)
        color = "0x5D687AFF"
        if score > 0
            color = "0xC39B60FF"
            if score >= 6 then color = "0xB6AE62FF"
            if score >= 7 then color = "0x72BAA4FF"
            if score >= 8 then color = "0x45D4B0FF"
            if score >= 9 then color = "0x54E6C8FF"
        end if
        cell = card.createChild("Rectangle")
        cell.translation = [8, 48]
        cell.width = 76
        cell.height = 45
        cell.color = color
        lb = Det_Label(card, Str_Of(ep.code), 0, 7, 92, 36, 22, "Medium")
        lb.horizAlign = "center"
        if score <= 0 then valText = "–"
        lb = Det_Label(card, valText, 0, 49, 92, 42, 25, "Bold")
        lb.horizAlign = "center"
        if score > 0 then lb.color = "0x142A2AFF"
        nodes.Push({ ring: Det_Ring(card, 0, 0, 92, 112) })
    end for
    label = Det_Label(m.lower, L("Notas disponibles de esta temporada"), 120, y + 186, 1680, 40, 23, "Regular")
    m.sections.Push({ id: "episodeRatings", group: group, nodes: nodes, index: 0, step: 104, y: y })
    return y + 270
end function

function Det_Trailer(y as integer) as integer
    Det_Head(L("Tráilers"), y)
    group = m.lower.createChild("Group")
    group.translation = [120, y + 58]
    bg = Det_Glass(group, 0, 0, 448, 252)
    art = group.createChild("Poster")
    art.translation = [14, 14]
    art.width = 420
    art.height = 224
    art.loadDisplayMode = "scaleToZoom"
    art.uri = Str_Of(m.top.data.background)
    art.opacity = 0.55
    icon = group.createChild("Poster")
    icon.uri = "pkg:/images/s/ic_play_36.png"
    icon.translation = [190, 84]
    icon.width = 68
    icon.height = 68
    label = Det_Label(group, L("Reproducir tráiler"), 16, 190, 416, 46, 26, "Bold")
    label.horizAlign = "center"
    m.sections.Push({ id: "trailer", group: group, nodes: [{ ring: Det_Ring(group, 0, 0, 448, 252) }], index: 0, step: 0, y: y })
    return y + 370
end function

sub Det_TrailerChanged()
    if m.top.extra = invalid then return
    ex = m.top.extra
    if ex.Count() = 0 then return
    m.forceKeep = true
    onExtra()
    m.forceKeep = false
end sub

function Det_Orgs(ex as object, y as integer, saved as object) as integer
    list = []
    if type(ex.networks) = "roArray" then list.Append(ex.networks)
    if type(ex.companies) = "roArray" then list.Append(ex.companies)
    if list.Count() = 0 then return y
    Det_Head(L("Redes y estudios"), y)
    group = m.lower.createChild("Group")
    group.translation = [120, y + 58]
    nodes = []
    for i = 0 to list.Count() - 1
        c = list[i]
        card = group.createChild("Group")
        card.translation = [i * 250, 0]
        bg = Det_Glass(card, 0, 0, 224, 115)
        pic = invalid
        if Str_Of(c.logo) <> ""
            pic = card.createChild("Poster")
            pic.translation = [18, 12]
            pic.width = 188
            pic.height = 91
            pic.loadDisplayMode = "scaleToFit"
        else
            lb = Det_Label(card, Str_Of(c.name), 10, 0, 204, 115, 23, "Bold")
            lb.horizAlign = "center"
            lb.vertAlign = "center"
            lb.wrap = true
            lb.maxLines = 2
        end if
        nodes.Push({ ring: Det_Ring(card, 0, 0, 224, 115), action: "org:" + i.ToStr(), art: pic, url: Str_Of(c.logo) })
    end for
    idx = ToInt(saved.orgs, 0)
    if idx < 0 or idx >= nodes.Count() then idx = 0
    m.sections.Push({ id: "orgs", group: group, nodes: nodes, index: idx, step: 250, y: y })
    return y + 235
end function

sub Det_Clock()
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    m.clockLabel.text = Right("0" + dt.GetHours().ToStr(), 2) + ":" + Right("0" + dt.GetMinutes().ToStr(), 2)
end sub

sub Det_ArtWindow(nodes as object, idx as integer, count as integer, active as boolean)
    first = idx - count + 2
    if first < 0 then first = 0
    for i = 0 to nodes.Count() - 1
        n = nodes[i]
        if n.art <> invalid
            want = ""
            if active and i >= first and i < first + count + 2 then want = n.url
            if n.art.uri <> want then n.art.uri = want
        end if
    end for
end sub

function Det_Production(ex as object, y as integer) as integer
    if m.wikiId = "" and Str_Of(ex.crew) = "" and Str_Of(ex.releaseInfo) = "" then return y
    Det_Head(L("Ficha de producción"), y)
    group = m.lower.createChild("Group")
    group.translation = [120, y + 58]
    parts = []
    if Str_Of(ex.crew) <> "" then parts.Push(ex.crew)
    if Str_Of(ex.releaseInfo) <> "" then parts.Push(L("Año") + ": " + ex.releaseInfo)
    if Str_Of(ex.runtime) <> "" then parts.Push(L("Duración") + ": " + ex.runtime)
    if Str_Of(ex.productionStatus) <> "" then parts.Push(ex.productionStatus)
    if m.wikiResult <> invalid
        if type(m.wikiResult.lines) = "roArray" then parts.Append(m.wikiResult.lines)
    end if
    if parts.Count() = 0 then parts.Push(L("Información no disponible"))
    bg = Det_Glass(group, 0, 0, 1680, 330)
    label = Det_Label(group, parts.Join(Chr(10)), 28, 24, 1624, 0, 26, "Regular")
    label.wrap = true
    label.maxLines = 7
    textH = Int(label.boundingRect().height)
    if textH < 34 then textH = 34
    boxH = textH + 24 + 14 + 42 + 14
    bg.height = boxH
    m.wikiLabel = Det_Label(group, L("Datos adicionales · Wikidata"), 28, textH + 38, 1624, 42, 22, "Medium")
    if m.wikiResult <> invalid
        if m.wikiResult.ok = false then m.wikiLabel.text = L("Wikidata no disponible")
    end if
    m.sections.Push({ id: "production", group: group, nodes: [{ ring: Det_Ring(group, 0, 0, 1680, boxH) }], index: 0, step: 0, y: y })
    return y + boxH + 110
end function

sub Det_WikiStart()
    if m.wikiAttempted or m.wikiId = "" then return
    rx = CreateObject("roRegex", "^tt[0-9]+$", "")
    if not rx.IsMatch(m.wikiId) then return
    m.wikiAttempted = true
    m.wikiTask = CreateObject("roSGNode", "DetailWikiTask")
    m.wikiTask.imdb = m.wikiId
    m.wikiTask.observeField("result", "Det_WikiDone")
    m.wikiTask.control = "RUN"
end sub

sub Det_WikiDone(event as object)
    task = event.getRoSGNode()
    if m.wikiTask = invalid or not task.isSameNode(m.wikiTask) then return
    if task.imdb <> m.wikiId then return
    m.wikiResult = task.result
    m.wikiTask = invalid
    if not m.top.visible then return
    m.forceKeep = true
    onExtra()
    m.forceKeep = false
end sub
