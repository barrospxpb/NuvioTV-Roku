sub init()
    St_Migrate()
    m.top.backgroundColor = "0x0C0C0FFF"
    m.top.backgroundUri = ""
    m.hero = m.top.findNode("hero")
    m.hero.observeField("immersive", "onHeroImmersive")
    m.hero.homeRefined = true
    m.homePage = m.top.findNode("homePage")
    m.homeRows = m.top.findNode("homeRows")
    m.emptyState = m.top.findNode("emptyState")
    m.emptyTitle = m.top.findNode("emptyTitle")
    m.emptyBody = m.top.findNode("emptyBody")
    m.emptyQr = m.top.findNode("emptyQr")
    m.searchPage = m.top.findNode("searchPage")
    m.searchText = m.top.findNode("searchText")
    m.searchStatus = m.top.findNode("searchStatus")
    m.searchRows = m.top.findNode("searchRows")
    m.libraryPage = m.top.findNode("libraryPage")
    m.libraryRows = m.top.findNode("libraryRows")
    m.libraryEmpty = m.top.findNode("libraryEmpty")
    m.libraryView = m.top.findNode("libraryView")
    m.libraryView.observeField("chosen", "onLibraryChosen")
    m.folderReturnLibrary = false
    m.folderSources = []
    m.folderPaged = false
    m.folderLeaving = false
    m.folderHeader = false
    m.folderTabs = []
    m.folderTabAt = 0
    m.folderPane = m.top.findNode("folderPane")
    m.folderBar = m.top.findNode("folderBar")
    m.folderBar.observeField("event", "onFolderBar")
    m.folderArtTask = invalid
    m.folderArtId = ""
    m.folderArtTimer = CreateObject("roSGNode", "Timer")
    m.folderArtTimer.duration = 0.35
    m.folderArtTimer.repeat = false
    m.folderArtTimer.observeField("fire", "onFolderArtTimer")
    m.top.findNode("folderBrand").observeField("loadStatus", "onFolderBrandStatus")
    m.nav = m.top.findNode("nav")
    m.details = m.top.findNode("details")
    m.list = m.top.findNode("list")
    m.settings = m.top.findNode("settings")
    m.loginTimer = m.top.findNode("loginTimer")
    m.settingsOpen = false
    m.login = invalid
    m.loginPoll = invalid
    m.accountTask = invalid
    m.profiles = m.top.findNode("profiles")
    m.player = m.top.findNode("player")
    m.playerVideo = m.player.video
    m.loading = m.top.findNode("loading")
    m.skeleton = m.top.findNode("skeleton")
    m.spinner = m.top.findNode("spinner")
    m.spinner.poster.uri = "pkg:/images/spinner.png"
    m.spinner.poster.width = 96
    m.spinner.poster.height = 96
    m.skeleton.observeField("visible", "onSkeletonVisible")
    m.loadingText = m.top.findNode("loadingText")
    m.loadingHint = m.top.findNode("loadingHint")
    m.heroTimer = m.top.findNode("heroTimer")
    m.expanded = m.top.findNode("expanded")
    m.expandTimer = m.top.findNode("expandTimer")
    m.autoTimer = m.top.findNode("autoTimer")
    m.subsWait = m.top.findNode("subsWait")
    m.streamsScreen = m.top.findNode("streamsScreen")
    m.trailerPlayer = m.top.findNode("trailerPlayer")
    m.sheet = m.top.findNode("sheet")
    m.ratePanel = m.top.findNode("ratePanel")
    m.ratePanel.observeField("result", "onRatePanel")
    m.auth = m.top.findNode("auth")
    m.auth.observeField("event", "onAuthEvent")
    m.partyJoin = m.top.findNode("partyJoin")
    m.partyJoin.observeField("event", "onPartyJoinEvent")
    m.partyPanel = m.top.findNode("partyPanel")
    m.partyPanel.observeField("event", "onPartyPanelEvent")
    m.trackAuth = m.top.findNode("trackAuth")
    m.trackAuth.observeField("event", "onTrackAuthEvent")
    m.updatePrompt = m.top.findNode("updatePrompt")
    m.updatePrompt.observeField("event", "onUpdateEvent")
    m.toast = m.top.findNode("toast")
    m.sheet.observeField("chosen", "onSheetChosen")
    m.sheet.observeField("closed", "onSheetClosed")
    m.streamsOpen = false
    m.trailerOpen = false
    m.trailerTask = invalid
    m.cardTask = invalid
    m.cardItem = invalid
    m.searchTimer = m.top.findNode("searchTimer")
    m.top.findNode("searchHeading").font.size = 56
    L_Texts(["searchHeading", "searchStatus", "libraryEmpty", "loadingHint"])

    m.stack = []
    m.manifests = []
    m.catalogs = []
    m.ctx = {}
    m.metaCache = {}
    m.metaCacheCount = 0
    m.page = "home"
    m.area = "page"
    m.detailsOpen = false
    m.homeLoaded = false
    m.needsReload = false
    m.busy = false
    m.lastSaved = 0
    m.kbKind = ""
    m.kbData = {}
    m.lastQuery = ""
    m.heroItem = invalid
    m.heroTask = invalid
    m.catalogTask = invalid
    m.metaTask = invalid
    m.streamTask = invalid
    m.subtitleTask = invalid
    m.importTask = invalid
    m.searchTask = invalid
    m.autoPlay = false
    m.searchFocus = "keyboard"
    m.searchRoot = CreateObject("roSGNode", "ContentNode")

    m.global.addFields({ accent: "0x7C4DFFFF" })
    m.global.addField("focusCard", "node", true)
    m.global.addFields({ expandShift: 0.0, expandIndex: -1, syncDirty: 0, corners: "auto" })
    Mask_Global()
    m.global.observeField("syncDirty", "onSyncDirty")
    m.global.addField("activity", "boolean", true)
    m.global.addField("stVer", "integer", false)
    m.global.addField("trackPush", "integer", false)
    m.global.observeField("trackPush", "onTrackPush")
    m.global.addField("stVerBig", "integer", false)
    m.global.addField("gifUrl", "string", false)
    m.global.addField("gifCard", "node", true)
    m.global.observeField("gifCard", "onGifCard")
    m.gifLayer = CreateObject("roSGNode", "Group")
    m.gifArt = invalid
    Gif_Bind()
    m.gifTimer = m.top.createChild("Timer")
    m.gifTimer.duration = 0.45
    m.gifTimer.repeat = false
    m.gifTimer.observeField("fire", "Gif_Show")
    m.gifWait = m.top.createChild("Timer")
    m.gifWait.duration = 7
    m.gifWait.repeat = false
    m.gifWait.observeField("fire", "onGifWait")
    m.gifTick = m.top.createChild("Timer")
    m.gifTick.duration = 0.1
    m.gifTick.repeat = true
    m.gifTick.observeField("fire", "onGifTick")
    m.gifUrl = ""
    m.gifPosters = []
    m.global.observeField("activity", "Ambient_Poke")
    m.ambient = m.top.findNode("ambient")
    m.ambient.observeField("closed", "Ambient_Close")
    m.ambientClock = CreateObject("roTimespan")
    m.ambientTimer = m.top.createChild("Timer")
    m.ambientTimer.duration = 10
    m.ambientTimer.repeat = true
    m.ambientTimer.observeField("fire", "onAmbientTimer")
    m.ambientTimer.control = "start"
    m.pushTimer = m.top.createChild("Timer")
    m.pushTimer.duration = 8
    m.pushTimer.observeField("fire", "onPushTimer")
    m.progressTimer = m.top.createChild("Timer")
    m.progressTimer.duration = 300
    m.progressTimer.repeat = true
    m.progressTimer.observeField("fire", "onProgressTimer")
    m.progressTimer.control = "start"
    m.progressSoon = m.top.createChild("Timer")
    m.progressSoon.duration = 12
    m.progressSoon.observeField("fire", "onProgressTimer")
    m.global.addField("expandRow", "node", false)
    m.global.observeField("focusCard", "onFocusCard")
    m.expandTimer.observeField("fire", "onExpandTimer")
    m.autoTimer.observeField("fire", "onAutoTimer")
    m.subsWait.observeField("fire", "onSubsWait")
    m.streamsScreen.observeField("event", "onStreamsEvent")
    m.trailerPlayer.observeField("event", "onTrailerEvent")
    for each rows in [m.homeRows, m.searchRows, m.libraryRows]
        rows.rowLabelFont = NV_InterFont("Bold", 32)
        rows.observeField("rowItemSelected", "onRowSelected")
        rows.observeField("rowItemFocused", "onRowFocused")
        rows.observeField("currFocusRow", "onRowsMove")
    end for

    homeRowFont = CreateObject("roSGNode", "Font")
    homeRowFont.uri = "pkg:/fonts/InterDisplay-Bold.ttf"
    homeRowFont.size = 33
    m.homeRows.rowLabelFont = homeRowFont

    m.keyboard = m.top.findNode("searchKeyboard")
    m.searchResultsHeading = m.top.findNode("searchResultsHeading")
    m.keyboard.observeField("text", "onSearchText")
    Disc_Setup()
    m.searchTimer.observeField("fire", "onSearchTimer")
    m.heroTimer.observeField("fire", "onHeroTimer")

    m.nav.observeField("chosen", "onNavChosen")
    m.nav.observeField("leave", "onNavLeave")
    Live_Setup()
    m.details.observeField("selected", "onDetailsSelected")
    m.details.observeField("back", "onDetailsBack")
    m.list.observeField("selected", "onListSelected")
    m.list.observeField("back", "onListBack")
    m.profiles.observeField("selected", "onProfileChosen")
    m.pinPad = m.top.findNode("pinPad")
    m.pinPad.observeField("pin", "onPinEntered")
    m.pinPad.observeField("cancel", "onPinCancel")
    m.settings.observeField("event", "onSettingsEvent")
    m.settings.observeField("back", "onSettingsBack")
    m.settings.observeField("leave", "onSettingsLeave")
    m.loginTimer.observeField("fire", "onLoginTimer")
    m.player.observeField("event", "onPlayerEvent")
    m.playerVideo.observeField("position", "onPlayerPosition")
    m.playerVideo.observeField("state", "onPlayerVideoState")
    m.scrobbleState = ""

    startServer()

    applyTheme()
    if Auth_ShouldGate()
        Auth_Open("onboarding")
    else if St_Integrations().nuvioAccess <> "" and Left(St_ActiveProfile().id, 1) <> "n"
        ' A migrated/old session must not display a fabricated local Principal.
        m.auth.mode = "onboarding"
        m.auth.visible = true
        m.auth.status = "Restaurando seus perfis do Nuvio..."
        m.auth.setFocus(true)
        Auth_Approved()
    else
        Profile_Startup()
        startQuietSync()
    end if
    ' Login and profile screens are the first complete screen for those viewers.
    if m.auth.visible or m.profiles.visible then Launch_Done()
    ' Build 131: the update notice is off. It read the releases of another app (NuvioTVSmart-Roku);
    ' this channel is updated by Roku itself.
end sub

sub onSyncDirty()
    if St_Integrations().nuvioAccess = "" then return
    m.pushTimer.control = "stop"
    m.pushTimer.control = "start"
end sub

sub onPushTimer()
    if m.accountTask <> invalid or m.pushTask <> invalid
        m.pushTimer.control = "start"
        return
    end if
    m.pushTask = CreateObject("roSGNode", "AccountTask")
    m.pushTask.mode = "nuvioPush"
    m.pushTask.observeField("result", "onPushDone")
    m.pushTask.control = "RUN"
end sub

sub onPushDone()
    m.pushTask = invalid
end sub

sub startServer()
    m.server = CreateObject("roSGNode", "ServerTask")
    m.server.observeField("changed", "onServerChanged")
    m.server.observeField("state", "onServerState")
    if m.serverNames <> invalid then m.server.addonNames = m.serverNames
    if m.catalogs <> invalid then m.server.catalogs = m.catalogs
    m.server.control = "RUN"
end sub

sub onServerState()
    if m.server = invalid then return
    st = m.server.state
    if st = "stop" or st = "done"
        m.server.unobserveField("changed")
        m.server.unobserveField("state")
        m.server = invalid
        if m.serverRestarts = invalid then m.serverRestarts = 0
        if m.serverRestarts < 20
            m.serverRestarts = m.serverRestarts + 1
            startServer()
        end if
    end if
end sub

sub applyTheme()
    m.prefs = St_Prefs()
    if m.disc <> invalid then Disc_Location()
    m.accent = "0x" + m.prefs.accent + "FF"
    m.global.accent = m.accent
    m.list.accent = m.accent
    m.settings.accent = m.accent
    m.details.accent = m.accent
    m.player.accent = m.accent
    m.nav.accent = m.accent
    m.nav.modern = Bool_Of(St_Pref("navModern"), false)
    m.nav.blur = Bool_Of(St_Pref("navBlur"), false)
    m.nav.collapsed = Bool_Of(St_Pref("navCollapsed"), false)
    m.streamsScreen.accent = m.accent
    m.ui = {
        expandOn: Bool_Of(St_Pref("expandPoster"), true)
        expandDelay: ToInt(St_Pref("expandDelay"), 3)
        expandTrailer: Bool_Of(St_Pref("expandTrailer"), false)
        expandMuted: Bool_Of(St_Pref("expandMuted"), true)
        trailerTarget: Str_Of(St_Pref("trailerTarget"))
    }
    if m.ui.expandDelay < 1 then m.ui.expandDelay = 1
    Grid_Layout()
    profile = St_ActiveProfile()
    m.nav.profileName = Str_Glyphs(Str_Of(profile.name))
    m.nav.profileColor = St_ProfileColor(St_ActiveProfileIndex())
    m.nav.profileAvatar = Str_Of(profile.avatar)
    if m.prefs.captions
        m.playerVideo.globalCaptionMode = "On"
    else
        m.playerVideo.globalCaptionMode = "Off"
    end if
end sub

sub showProfiles()
    list = []
    profiles = St_Profiles()
    for i = 0 to profiles.Count() - 1
        list.Push({ id: profiles[i].id, name: profiles[i].name, color: St_ProfileColor(i), avatar: Str_Of(profiles[i].avatar), pin: profiles[i].pin = true })
    end for
    m.profiles.profiles = list
    m.profiles.visible = true
    if not m.pinPad.visible then m.profiles.setFocus(true)
end sub

sub Profile_Startup()
    st = St_Settings()
    profiles = St_Profiles()
    idx = St_ProfileIndex(profiles, Str_Of(st.active))
    if not Bool_Of(st.rememberProfile, false) or idx < 0
        showProfiles()
        return
    end if
    if profiles[idx].pin = true and St_Integrations().nuvioAccess <> ""
        showProfiles()
        Pin_Open(profiles[idx])
        return
    end if
    Profile_Enter(profiles[idx].id)
end sub

sub onProfileChosen()
    pid = m.profiles.selected
    if pid = "__add"
        showKeyboard("pickerProfile", L("Nombre del perfil"), "", {})
        return
    end if
    profiles = St_Profiles()
    idx = St_ProfileIndex(profiles, pid)
    if idx >= 0 and profiles[idx].pin = true and St_Integrations().nuvioAccess <> ""
        Pin_Open(profiles[idx])
        return
    end if
    Profile_Enter(pid)
end sub

sub Pin_Open(profile as object)
    m.pinProfile = profile
    m.pinPad.face = { avatar: Str_Of(profile.avatar), color: St_ProfileColor(St_ProfileIndex(St_Profiles(), Str_Of(profile.id))) }
    m.pinPad.name = Str_Of(profile.name)
    m.pinPad.error = ""
    m.pinPad.working = false
    m.pinPad.visible = true
    m.pinPad.setFocus(true)
end sub

sub Pin_Close()
    m.pinPad.visible = false
    m.pinTask = invalid
    m.profiles.setFocus(true)
end sub

sub onPinCancel()
    if Live_PinCancel() then return
    Pin_Close()
end sub

sub onPinEntered()
    if Live_PinEntered() then return
    if m.pinProfile = invalid or m.pinPad.pin = "" then return
    m.pinPad.working = true
    m.pinTask = CreateObject("roSGNode", "AccountTask")
    m.pinTask.mode = "verifyPin"
    m.pinTask.params = { remote: ToInt(m.pinProfile.remote, 0), pin: m.pinPad.pin }
    m.pinTask.observeField("result", "onPinVerified")
    m.pinTask.control = "RUN"
end sub

sub onPinVerified(event as object)
    task = event.getRoSGNode()
    if m.pinTask = invalid or not task.isSameNode(m.pinTask) then return
    m.pinTask = invalid
    r = task.result
    m.pinPad.working = false
    if r = invalid or r.ok <> true
        msg = L("No se pudo verificar el PIN. Intenta de nuevo.")
        if r <> invalid and Str_Of(r.error) <> "" then msg = r.error
        m.pinPad.error = msg
        return
    end if
    if r.unlocked = true
        pid = m.pinProfile.id
        m.pinPad.visible = false
        Profile_Enter(pid)
        return
    end if
    if ToInt(r.retry, 0) > 0
        m.pinPad.error = L("Perfil bloqueado. Intenta de nuevo en") + " " + ToInt(r.retry, 0).ToStr() + " s."
    else
        m.pinPad.error = L("PIN incorrecto. Intenta de nuevo.")
    end if
end sub

sub Profile_Enter(pid as string)
    changed = St_Settings().active <> pid or not m.homeLoaded
    St_SetActiveProfile(pid)
    m.profiles.visible = false
    applyTheme()
    if changed
        Folder_Reset()
        m.needsReload = true
        m.stack.Clear()
        m.list.visible = false
        closeDetails(false)
        m.homeRows.content = invalid
        m.homeRows.visible = false
        m.area = "page"
        showPage("home")
        if not m.homeRows.isInFocusChain() and not overlayOpen() then Focus_Scene()
        startQuietSync()
    else
        focusCurrent()
    end if
end sub

sub loadHome()
    applyTheme()
    if not Bool_Of(m.homeLoaded, false) then Progress_Soon()
    m.homeLoaded = true
    m.needsReload = false
    m.emptyState.visible = false
    m.loadingHint.visible = false
    hasRows = m.homeRows.content <> invalid and m.homeRows.content.getChildCount() > 0 and m.homeRows.visible
    if not hasRows
        m.homeRows.visible = false
        m.hero.visible = false
        m.skeleton.visible = m.page = "home"
    end if
    if m.catalogTask <> invalid
        m.catalogTask.unobserveField("content")
        m.catalogTask.unobserveField("early")
        m.catalogTask.control = "STOP"
    end if
    m.diagHomeClock = CreateObject("roTimespan")
    print "[Diag Home 0ms] loading rows"
    m.catalogTask = CreateObject("roSGNode", "CatalogTask")
    m.catalogTask.observeField("early", "onCatalogsEarly")
    m.catalogTask.observeField("content", "onCatalogsLoaded")
    m.catalogTask.control = "RUN"
    if m.page = "home" and m.area = "page" and not overlayOpen()
        if hasRows
            m.hero.visible = true
            showHeroFor(getRowItem(m.homeRows, m.homeRows.rowItemFocused))
            focusPage()
        else
            Focus_Scene()
        end if
    end if
end sub

sub onSkeletonVisible()
    anim = m.top.findNode("skeletonPulse")
    if m.skeleton.visible then anim.control = "start" else anim.control = "stop"
end sub

sub Home_TakeTask(task as object)
    manifests = task.manifests
    catalogs = task.catalogs
    if manifests = invalid or manifests.Count() = 0 then return
    m.manifests = manifests
    if catalogs <> invalid then m.catalogs = catalogs
    names = {}
    for each entry in m.manifests
        names[entry.base] = entry.name
    end for
    m.serverNames = names
    if m.server <> invalid
        m.server.addonNames = names
        m.server.catalogs = m.catalogs
    end if
end sub

sub onCatalogsEarly(event as object)
    task = event.getRoSGNode()
    if m.catalogTask = invalid or not task.isSameNode(m.catalogTask) then return
    Home_TakeTask(task)
    content = task.early
    if content = invalid or content.getChildCount() = 0 then return
    Diag_Home("partial rows", content)
    Home_Show(content)
    Diag_Home("partial rows shown", content)
end sub

sub onCatalogsLoaded(event as object)
    task = event.getRoSGNode()
    if m.catalogTask = invalid or not task.isSameNode(m.catalogTask) then return
    Home_TakeTask(task)
    if task.manifests = invalid or task.manifests.Count() = 0
        m.manifests = []
        m.catalogs = []
    end if
    content = task.content
    m.skeleton.visible = false
    if content <> invalid and content.getChildCount() > 0
        Diag_Home("final rows", content)
        m.homeFinal = true
        Home_Show(content)
        m.homeFinal = false
        Diag_Home("final rows shown", content)
        Poster_Cache(m.homeRows.content)
    else
        m.homeRows.content = content
        m.homeRows.visible = false
        m.hero.visible = false
        showEmptyState(task.addonCount, task.failed)
        Launch_Done()
    end if
    if m.page = "library" then buildLibrary()
end sub

' Build 119: console timing of the Home rows. Prints only.
sub Diag_Home(label as string, content as object)
    if m.diagHomeClock = invalid then return
    print "[Diag Home "; m.diagHomeClock.TotalMilliseconds().ToStr(); "ms] "; label; " rows="; content.getChildCount()
end sub

function Home_RowKey(row as object) as string
    if row = invalid then return ""
    if Cw_IsRow(row) then return row.id
    if row.hasField("key") then return row.key
    return row.title
end function

function Home_RowSig(row as object) as string
    if row = invalid then return ""
    n = row.getChildCount()
    parts = [n.ToStr(), row.title]
    for i = 0 to n - 1
        if i > 5 then exit for
        c = row.getChild(i)
        if c.hasField("remote") then parts.Push(c.remote) else parts.Push(c.HDPosterUrl)
    end for
    return parts.Join("|")
end function

sub Poster_Localize(root as object)
    if root = invalid or m.posterMap = invalid then return
    for i = 0 to root.getChildCount() - 1
        row = root.getChild(i)
        for j = 0 to row.getChildCount() - 1
            item = row.getChild(j)
            local = m.posterMap[item.HDPosterUrl]
            if local <> invalid
                if not item.hasField("remote") then item.addFields({ remote: item.HDPosterUrl }) else item.remote = item.HDPosterUrl
                item.HDPosterUrl = local
            end if
        end for
    end for
end sub

sub Poster_Check()
    if m.posterMap = invalid or m.posterCheckTask <> invalid then return
    if m.posterMap.Count() = 0 then return
    task = CreateObject("roSGNode", "PosterCacheTask")
    task.checkOnly = true
    task.checkPaths = m.posterMap
    task.observeField("checkedMissing", "onPosterChecked")
    m.posterCheckTask = task
    task.control = "RUN"
end sub

sub onPosterChecked(event as object)
    task = event.getRoSGNode()
    if m.posterCheckTask = invalid or not task.isSameNode(m.posterCheckTask) then return
    m.posterCheckTask = invalid
    missing = task.checkedMissing
    if type(missing) <> "roAssociativeArray" or m.posterMap = invalid then return
    for each k in missing
        if m.posterMap.DoesExist(k) and m.posterMap[k] = missing[k] then m.posterMap.Delete(k)
    end for
end sub

sub Poster_Cache(root as object)
    if root = invalid then return
    urls = []
    for i = 0 to root.getChildCount() - 1
        row = root.getChild(i)
        for j = 0 to row.getChildCount() - 1
            if j >= 12 then exit for
            u = row.getChild(j).HDPosterUrl
            if Left(u, 4) = "http" then urls.Push(u)
        end for
    end for
    if urls.Count() = 0 then return
    Poster_Stop()
    m.posterTask = CreateObject("roSGNode", "PosterCacheTask")
    m.posterTask.urls = urls
    m.posterTask.observeField("result", "onPosterCache")
    m.posterTask.control = "RUN"
end sub

sub Poster_Stop()
    if m.posterTask = invalid then return
    m.posterTask.unobserveField("result")
    m.posterTask.cancel = true
    m.posterTask = invalid
end sub

sub onPosterCache(event as object)
    task = event.getRoSGNode()
    if m.posterTask = invalid or not task.isSameNode(m.posterTask) then return
    m.posterTask = invalid
    found = task.result
    if type(found) <> "roAssociativeArray" then return
    if m.posterMap = invalid then m.posterMap = {}
    for each k in found
        m.posterMap[k] = found[k]
    end for
end sub

' Build 121: rows arrive one by one and often belong in the middle of the list. Replacing
' the whole list threw the viewer back to the top. Change only what sits below the focused
' row; rows that belong above it wait in m.homeHeld until the viewer is back on the first row.
function Home_Merge(old as object, newRows as object, focus as dynamic) as boolean
    if Home_Grid() then return false
    if type(focus) <> "roArray" or focus.Count() = 0 then return false
    at = focus[0]
    if at < 0 or at >= old.getChildCount() then return false
    focusKey = Home_RowKey(old.getChild(at))
    anchor = Home_FindKey(newRows, focusKey)
    if anchor < 0
        ' The focused row is not in this batch yet. Keep the list; a later batch has it.
        ' In the final batch it is really gone (hidden or empty), so the list is replaced.
        if Bool_Of(m.homeFinal, false) then return false
        if at > 0 then print "[Diag Home] batch skipped, focused row not in it"
        return at > 0
    end if
    if at = 0 and anchor > 0 then return false
    sameAbove = at = anchor
    if sameAbove
        for i = 0 to at - 1
            if Home_RowKey(old.getChild(i)) <> Home_RowKey(newRows[i]) then sameAbove = false
        end for
    end if
    m.homeHeld = invalid
    if sameAbove
        for i = 0 to at - 1
            if Home_RowSig(old.getChild(i)) <> Home_RowSig(newRows[i]) then old.replaceChild(newRows[i], i)
        end for
    else
        above = []
        for i = 0 to anchor - 1
            above.Push(newRows[i])
        end for
        m.homeHeld = { key: focusKey, rows: above }
    end if
    place = at
    for i = anchor + 1 to newRows.Count() - 1
        place = place + 1
        key = Home_RowKey(newRows[i])
        found = -1
        for j = place to old.getChildCount() - 1
            if Home_RowKey(old.getChild(j)) = key
                found = j
                exit for
            end if
        end for
        if found < 0
            old.insertChild(newRows[i], place)
        else
            if found > place
                moved = old.getChild(found)
                old.removeChildIndex(found)
                old.insertChild(moved, place)
            end if
            if Home_RowSig(old.getChild(place)) <> Home_RowSig(newRows[i]) then old.replaceChild(newRows[i], place)
        end if
    end for
    while old.getChildCount() > place + 1
        old.removeChildIndex(old.getChildCount() - 1)
    end while
    applyRowSizes(m.homeRows)
    print "[Diag Home] merged, kept row="; at; " rows="; old.getChildCount(); " held="; m.homeHeld <> invalid
    return true
end function

function Home_FindKey(rows as object, key as string) as integer
    for i = 0 to rows.Count() - 1
        if Home_RowKey(rows[i]) = key then return i
    end for
    return -1
end function

' Back on the first row: place the rows that were waiting above the old position.
sub Home_ApplyHeld()
    held = m.homeHeld
    if held = invalid then return
    root = m.homeRows.content
    focus = m.homeRows.rowItemFocused
    if root = invalid or type(focus) <> "roArray" or focus.Count() = 0 then return
    if focus[0] <> 0 then return
    current = []
    for i = 0 to root.getChildCount() - 1
        current.Push(root.getChild(i))
    end for
    start = Home_FindKey(current, held.key)
    m.homeHeld = invalid
    if start < 0 then return
    wanted = []
    wanted.Append(held.rows)
    for i = start to current.Count() - 1
        wanted.Push(current[i])
    end for
    if Home_Merge(root, wanted, focus) then return
    ' A new first row arrived: show the full list from the top, where the viewer already is.
    content = CreateObject("roSGNode", "ContentNode")
    content.appendChildren(wanted)
    m.homeRows.content = content
    applyRowSizes(m.homeRows)
    m.homeRows.jumpToRowItem = [0, 0]
end sub

sub Home_Show(content as object)
    Poster_Localize(content)
    content = Home_Decorate(content)
    Live_HomeInsert(content)
    m.skeleton.visible = false
    m.emptyState.visible = false
    old = m.homeRows.content
    focused = m.homeRows.isInFocusChain()
    engaged = old <> invalid and old.getChildCount() > 0 and m.homeRows.visible
    if not engaged
        m.homeHeld = invalid
        m.homeRows.content = content
        applyRowSizes(m.homeRows)
        m.homeRows.visible = true
        if m.page = "home"
            m.hero.visible = true
            showHeroFor(getRowItem(m.homeRows, [0, 0]))
        end if
        if m.area = "page" and not overlayOpen() then focusPage()
        Launch_Done()
        return
    end if
    oldKeys = []
    for i = 0 to old.getChildCount() - 1
        oldKeys.Push(Home_RowKey(old.getChild(i)))
    end for
    newRows = []
    for i = 0 to content.getChildCount() - 1
        newRows.Push(content.getChild(i))
    end for
    prefix = oldKeys.Count() <= newRows.Count()
    if prefix
        for i = 0 to oldKeys.Count() - 1
            if oldKeys[i] <> Home_RowKey(newRows[i]) then prefix = false
        end for
    end if
    focus = m.homeRows.rowItemFocused
    if Home_Merge(old, newRows, focus)
        Home_Refocus()
        return
    end if
    m.homeHeld = invalid
    print "[Diag Home] list replaced"
    focusKey = ""
    if type(focus) = "roArray" and focus.Count() > 0 and focus[0] < oldKeys.Count() then focusKey = oldKeys[focus[0]]
    if prefix
        for i = oldKeys.Count() to newRows.Count() - 1
            old.appendChild(newRows[i])
        end for
        focusRow = -1
        if type(focus) = "roArray" and focus.Count() > 0 and focused then focusRow = focus[0]
        for i = 0 to oldKeys.Count() - 1
            if i <> focusRow and Home_RowSig(old.getChild(i)) <> Home_RowSig(newRows[i]) then old.replaceChild(newRows[i], i)
        end for
        applyRowSizes(m.homeRows)
        Home_Refocus()
        return
    end if
    m.homeRows.content = content
    applyRowSizes(m.homeRows)
    target = 0
    for i = 0 to newRows.Count() - 1
        if Home_RowKey(newRows[i]) = focusKey then target = i
    end for
    m.homeRows.jumpToRowItem = [target, 0]
    if focused then m.homeRows.setFocus(true)
    Home_Refocus()
end sub

sub Home_Refocus()
    if m.page <> "home" or m.area <> "page" or overlayOpen() or m.settingsOpen then return
    if m.homeRows.isInFocusChain() then return
    focusPage()
end sub

sub showEmptyState(addonCount as integer, failed as integer)
    if Live_HomeOnly() then return
    url = Net_ServerUrl()
    if addonCount = 0
        m.emptyTitle.text = L("Aún no tienes addons")
        body = L("Conecta tu celular al mismo wifi que el Roku, abre el navegador y entra a:") + chr(10) + url + chr(10) + chr(10)
        body = body + L("Desde ahí puedes agregar addons, importar colecciones y configurar todo.")
    else if failed >= addonCount
        m.emptyTitle.text = L("No se pudo conectar con tus addons")
        body = L("Ninguno de tus ") + addonCount.ToStr() + L(" addons respondió. Revisa que el Roku tenga internet y que las direcciones sean correctas.") + chr(10) + chr(10)
        body = body + L("Configuración desde el celular: ") + url
    else
        problems = []
        for each c in m.catalogs
            status = Str_Of(c.status)
            if status <> "" and status <> "ok" and problems.Count() < 4 then problems.Push(c.name + " (" + TypePlural(c.kind) + "): " + status)
        end for
        if problems.Count() > 0
            m.emptyTitle.text = L("Tus catálogos no cargaron")
            body = problems.Join(chr(10)) + chr(10) + chr(10)
        else
            m.emptyTitle.text = L("Tus addons no tienen catálogos visibles")
            body = L("Puede que todos los catálogos estén ocultos o que tus addons solo den enlaces. Agrega un addon de catálogos o revisa Ajustes > Catálogos.") + chr(10) + chr(10)
        end if
        body = body + L("Configuración desde el celular: ") + url
    end if
    m.emptyBody.text = body
    if url <> "" then m.emptyQr.uri = Net_QrUri(url)
    m.emptyState.visible = true
end sub

function overlayOpen() as boolean
    return m.ambient.active or m.sheet.visible or m.ratePanel.visible or m.updatePrompt.visible or m.auth.visible or m.trackAuth.visible or m.partyPanel.visible or m.partyJoin.visible or m.player.visible or m.trailerOpen or m.profiles.visible or m.streamsOpen or m.stack.Count() > 0 or m.detailsOpen or m.settingsOpen
end function

sub focusCurrent()
    if Bool_Of(m.immersiveOn, false) then Hero_EndImmersive()
    if m.top.dialog <> invalid then return
    if m.ambient.active
        m.ambient.setFocus(true)
        return
    end if
    if m.ratePanel.visible
        m.ratePanel.setFocus(true)
        return
    end if
    if m.sheet.visible
        m.sheet.setFocus(true)
    else if m.updatePrompt.visible
        m.updatePrompt.setFocus(true)
    else if m.auth.visible
        m.auth.setFocus(true)
    else if m.trackAuth.visible
        m.trackAuth.setFocus(true)
    else if m.partyPanel.visible
        m.partyPanel.setFocus(true)
    else if m.partyJoin.visible
        m.partyJoin.setFocus(true)
    else if m.trailerOpen
        m.trailerPlayer.setFocus(true)
    else if m.player.visible
        m.player.setFocus(true)
    else if m.streamsOpen
        m.streamsScreen.setFocus(true)
    else if m.profiles.visible
        m.profiles.setFocus(true)
    else if m.stack.Count() > 0
        m.list.setFocus(true)
    else if m.settingsOpen
        m.settings.setFocus(true)
    else if m.detailsOpen and not m.details.visible and m.ctx <> invalid and Bool_Of(m.ctx.direct, false)
        closeDetails(true)
    else if m.detailsOpen
        m.details.setFocus(true)
    else if m.area = "nav"
        m.nav.setFocus(true)
    else
        focusPage()
    end if
end sub

sub Toast_Show(text as string)
    m.toast.text = text
end sub

sub focusNav()
    hideExpanded()
    m.area = "nav"
    m.nav.setFocus(true)
end sub

sub onNavLeave()
    if m.settingsOpen
        m.settings.setFocus(true)
        return
    end if
    m.area = "page"
    focusPage()
end sub

sub onSettingsLeave()
    m.nav.setFocus(true)
end sub

sub onNavChosen()
    choice = m.nav.chosen
    if m.settingsOpen and choice <> "settings"
        m.settingsOpen = false
        m.settings.visible = false
    end if
    if choice = "profile"
        showProfiles()
    else if choice = "settings"
        openSettings()
    else
        m.area = "page"
        showPage(choice)
    end if
end sub

function getRowItem(rows as object, cell as dynamic) as dynamic
    if type(cell) <> "roArray" or cell.Count() < 2 then return invalid
    root = rows.content
    if root = invalid then return invalid
    row = root.getChild(cell[0])
    if row = invalid then return invalid
    return row.getChild(cell[1])
end function

sub onRowsMove(event as object)
    if m.gifArt = invalid then return
    if not m.gifLayer.visible and m.gifUrl = "" then return
    rows = event.getRoSGNode()
    focus = rows.rowItemFocused
    if type(focus) <> "roArray" or focus.Count() < 1 then return
    if Abs(event.getData() - focus[0]) > 0.02 then Gif_Hide()
end sub

sub onRowFocused(event as object)
    if Bool_Of(m.folderLeaving, false) then return
    Ambient_Poke()
    Gif_Hide()
    if m.global.gifCard <> invalid then m.gifTimer.control = "start"
    hideExpanded()
    rows = event.getRoSGNode()
    if rows.isSameNode(m.searchRows) then return
    if rows.isSameNode(m.libraryRows) and m.page <> "folder" then return
    if m.page = "folder" and rows.isSameNode(m.libraryRows) and Bool_Of(m.folderPaged, false)
        Folder_Focus()
        return
    end if
    m.heroRows = rows
    if m.heroDelay = invalid
        m.heroDelay = CreateObject("roSGNode", "Timer")
        m.heroDelay.repeat = false
        m.heroDelay.duration = 0.2
        m.heroDelay.observeField("fire", "onHeroDelay")
        showHeroFor(getRowItem(rows, rows.rowItemFocused))
        Hero_Prefetch(rows)
        return
    end if
    m.heroDelay.control = "stop"
    m.heroDelay.control = "start"
end sub

sub onHeroDelay()
    rows = m.heroRows
    if rows = invalid then return
    if rows.isSameNode(m.homeRows) and m.homeHeld <> invalid then Home_ApplyHeld()
    showHeroFor(getRowItem(rows, rows.rowItemFocused))
    if m.area = "page" then Hero_Prefetch(rows)
end sub

sub Hero_Prefetch(rows as object)
    focus = rows.rowItemFocused
    if type(focus) <> "roArray" or focus.Count() < 2 or rows.content = invalid then return
    items = []
    row = rows.content.getChild(focus[0])
    if row <> invalid
        for each offset in [1, 2, -1]
            item = row.getChild(focus[1] + offset)
            if item <> invalid then items.Push(item)
        end for
    end if
    below = rows.content.getChild(focus[0] + 1)
    if below <> invalid and below.getChildCount() > 0 then items.Push(below.getChild(0))
    preload = []
    logos = []
    queue = []
    for each item in items
        if item.itemType <> "folder" and item.itemType <> "seeall" and item.hasField("metaId")
            meta = m.metaCache[item.metaId]
            d = HomeArt_Data(item, heroData(item, meta))
            if d.background <> "" then preload.Push({ kind: "bg", url: d.background })
            if d.logo <> "" then logos.Push({ kind: "logo", url: d.logo })
            if m.page <> "home" and meta = invalid and item.metaId <> "" then queue.Push(item)
        else if item.itemType = "folder" and Str_Of(item.background) <> ""
            preload.Push({ kind: "bg", url: item.background })
        end if
    end for
    ' Logos first, as in the Legacy: use the existing cache and task budget.
    for each art in preload
        logos.Push(art)
    end for
    m.hero.preload = logos
    m.prefetchQueue = queue
    if m.prefetchTask = invalid then Prefetch_Next()
end sub

sub Prefetch_Next()
    m.prefetchTask = invalid
    if type(m.prefetchQueue) <> "roArray" then return
    while m.prefetchQueue.Count() > 0
        item = m.prefetchQueue.Shift()
        if m.metaCache[item.metaId] = invalid and m.manifests.Count() > 0
            task = CreateObject("roSGNode", "MetaTask")
            task.manifests = m.manifests
            task.kind = item.itemType
            task.metaId = item.metaId
            task.observeField("meta", "onPrefetchMeta")
            task.control = "RUN"
            m.prefetchTask = task
            return
        end if
    end while
end sub

sub onPrefetchMeta(event as object)
    task = event.getRoSGNode()
    meta = task.meta
    if meta <> invalid
        cacheMeta(task.metaId, meta)
        if m.heroItem <> invalid and m.heroItem.metaId = task.metaId then m.hero.data = HomeArt_Data(m.heroItem, heroData(m.heroItem, meta))
    end if
    Prefetch_Next()
end sub

sub onRowSelected(event as object)
    if m.busy then return
    rows = event.getRoSGNode()
    if rows.isSameNode(m.libraryRows)
        if Bool_Of(m.folderLeaving, false) or m.page <> "folder" then return
        if not m.libraryRows.isInFocusChain() then return
    end if
    if rows.isSameNode(m.searchRows) and Str_Of(m.lastQuery) <> "" then St_AddSearch(m.lastQuery)
    item = getRowItem(rows, rows.rowItemSelected)
    if item = invalid then return
    if item.itemType = "seeall"
        try
            Grid_SeeAll(item)
        catch e
            Grid_Error(e)
        end try
        return
    end if
    if Cloud_IsItem(item)
        Cloud_Open()
        return
    end if
    if Live_Select(item) then return
    if item.itemType = "folder"
        openFolder(item)
        return
    end if
    focus = rows.rowItemSelected
    row = invalid
    if type(focus) = "roArray" and rows.content <> invalid then row = rows.content.getChild(focus[0])
    if Cw_IsRow(row)
        Cw_Select(item)
        return
    end if
    openDetails(item)
end sub

sub Cw_Select(item as object)
    mode = Str_Of(St_Pref("cwOpen"))
    upcoming = item.hasField("released") and Cw_Upcoming(Str_Of(item.released), Cw_Today())
    if mode = "details" or (mode = "upcoming" and upcoming)
        openDetails(item)
        return
    end if
    Continue_Play(item, "play")
end sub

sub onTrackPush()
    if m.trackPushTimer = invalid
        m.trackPushTimer = CreateObject("roSGNode", "Timer")
        m.trackPushTimer.repeat = false
        m.trackPushTimer.duration = 3
        m.trackPushTimer.observeField("fire", "onTrackPushRun")
    end if
    m.trackPushTimer.control = "stop"
    m.trackPushTimer.control = "start"
end sub

sub onTrackPushRun()
    task = CreateObject("roSGNode", "AccountTask")
    task.mode = "watchPush"
    task.control = "RUN"
    m.trackPushTask = task
end sub

sub Continue_Play(item as object, action as string)
    openDetails(item)
    m.details.visible = false
    m.ctx.direct = true
    m.ctx.cwAuto = action = "play"
    if item.hasField("cwNext") and Str_Of(item.videoId) <> ""
        m.ctx.cwPick = { videoId: Str_Of(item.videoId), nextUp: item.cwNext, at: ToInt(item.cwAt, 0), season: ToInt(item.cwSeason, -1), episode: ToInt(item.cwEpisode, -1), alt: Str_Of(item.altIds), label: Str_Of(item.episodeLabel) }
    end if
    if action = "restart" then m.ctx.restartSame = true
    runDetailAction(action)
end sub

sub openFolder(item as object)
    if not item.hasField("folder") then return
    folder = {}
    folder.Append(item.folder)
    if item.hasField("logo") and Str_Of(item.logo) <> "" then folder.logo = item.logo
    Folder_Open(item.title, folder)
end sub

sub onFolderLoaded(event as object)
    task = event.getRoSGNode()
    if m.folderTask = invalid or not task.isSameNode(m.folderTask) then return
    m.folderTask = invalid
    if Bool_Of(m.folderPaged, false)
        fails = task.folderFails
        if type(fails) = "roArray" and fails.Count() > 0 then Toast_Show(L("No se pudo cargar:") + " " + fails.Join(", "))
        Folder_Receive(task)
        return
    end if
    hideBusy()
    grid = Bool_Of(m.folderGrid, false)
    m.folderGrid = false
    root = task.content
    fails = task.folderFails
    detail = ""
    if type(fails) = "roArray" and fails.Count() > 0 then detail = fails.Join(chr(10))
    if root = invalid or root.getChildCount() = 0
        text = L("Esta carpeta no tiene catálogos de tus addons instalados.")
        if detail <> "" then text = L("No se pudo cargar:") + chr(10) + detail
        showMessage(m.folderTitle.Replace(Chr(164), "").Trim(), text)
        return
    end if
    if detail <> "" then Toast_Show(L("No se pudo cargar:") + " " + fails.Join(", "))
    try
        m.libraryRows.content = invalid
        m.libraryGrid = grid
        Grid_Layout()
        m.libraryRows.content = root
        applyRowSizes(m.libraryRows)
        m.area = "page"
        showPage("folder")
    catch e
        Grid_Error(e)
    end try
end sub

sub Grid_Error(e as object)
    hideBusy()
    where = ""
    if type(e.backtrace) = "roArray" and e.backtrace.Count() > 0
        last = e.backtrace[e.backtrace.Count() - 1]
        if type(last) = "roAssociativeArray" then where = Str_Of(last.function) + " · " + Str_Any(last.line_number)
    end if
    showMessage(L("Ver todo"), Str_Of(e.message) + chr(10) + where)
end sub

sub showHeroFor(item as dynamic)
    if item = invalid then return
    Home_HeroState()
    if item.itemType = "seeall" then return
    if item.itemType = "folder"
        m.heroItem = item
        m.heroTimer.control = "stop"
        hide = item.hasField("hideTitle") and item.hideTitle = true
        title = item.title
        line = item.metaLine
        if hide
            title = ""
            line = ""
        end if
        logo = ""
        if item.hasField("logo") then logo = item.logo
        desc = ""
        if item.hasField("heroDescription") then desc = Str_Of(item.heroDescription)
        own = Folder_Hero(item)
        if own <> invalid
            own.description = desc
            m.hero.data = own
        else
            m.hero.data = { title: title, logo: logo, background: item.background, rating: "", metaLine: line, description: desc }
        end if
        video = ""
        if item.hasField("heroVideo") then video = item.heroVideo
        hasGif = item.hasField("gif") and item.gif <> ""
        if video <> "" and not hasGif and m.page = "home"
            m.heroTrailerOn = true
            m.hero.trailer = { url: video }
        else if Bool_Of(m.heroTrailerOn, false)
            m.heroTrailerOn = false
            m.hero.trailer = {}
        end if
        return
    end if
    if Bool_Of(m.heroTrailerOn, false)
        if m.cardItem = invalid or not m.cardItem.isSameNode(item)
            m.heroTrailerOn = false
            m.hero.trailer = {}
        end if
    end if
    m.heroItem = item
    cached = m.metaCache[item.metaId]
    d = heroData(item, cached)
    artKey = ""
    if m.page = "home" then artKey = TitleArt_Key(item.itemType, item.metaId)
    if cached = invalid and artKey = ""
        if m.logoCache = invalid then m.logoCache = {}
        quick = m.logoCache[item.metaId]
        ' Keep any catalog artwork visible while an optional logo lookup runs.
        if quick = invalid and item.metaId <> "" then Logo_Start(item)
    end if
    m.hero.data = HomeArt_Data(item, d)
    if artKey <> ""
        if not HomeArt_Enabled(item) or HomeArt_CatalogLogo(item) = ""
            TitleArt_Start("home", item.itemType, item.metaId, artKey)
        else if m.titleArtHomeTask <> invalid
            ' A catalog logo already exists: stop an obsolete lookup from the previous focus.
            m.titleArtHomeTask.unobserveField("result")
            m.titleArtHomeTask.control = "STOP"
            m.titleArtHomeTask = invalid
        end if
    end if
    m.heroTimer.control = "stop"
    m.heroTimer.duration = 0.25
    if m.page = "home" then m.heroTimer.duration = 0.8
    if m.metaCache[item.metaId] = invalid then m.heroTimer.control = "start"
end sub

function heroData(item as object, meta as dynamic) as object
    itemLogo = Str_Of(item.logo)
    itemBg = Str_Of(item.background)
    logo = itemLogo
    background = itemBg
    rating = item.rating
    metaLine = item.metaLine
    description = item.description
    title = item.title
    imdb = ""
    if Left(item.metaId, 2) = "tt" then imdb = item.metaId.Split(":")[0]
    if meta <> invalid
        if Str_Of(meta.imdb) <> "" then imdb = meta.imdb
        ' Prefer the artwork that also feeds the full Details page.
        if Str_Of(meta.logo) <> "" then logo = meta.logo
        if Str_Of(meta.background) <> "" then background = meta.background
        if rating = "" then rating = Str_Of(meta.imdbRating)
        if description = "" or item.videoId <> "" then description = Str_OneLine(meta.description)
        if title = "" then title = Str_Of(meta.name)
        line = Meta_Line(item.itemType, meta)
        if item.videoId = "" and Len(line) > Len(metaLine) then metaLine = line
    end if
    if (meta = invalid or Str_Of(meta.logo) = "") and m.logoCache <> invalid and Str_Of(m.logoCache[item.metaId]) <> "" then logo = m.logoCache[item.metaId]
    hubLogo = Img_Logo(imdb)
    hubBg = Img_Background(imdb)
    if logo = "" then logo = hubLogo
    if background = "" or background = item.HDPosterUrl
        if hubBg <> "" then background = hubBg
    end if
    if background = "" then background = item.HDPosterUrl
    logoFallback = itemLogo
    if logoFallback = "" or logoFallback = logo then logoFallback = hubLogo
    if logoFallback = logo then logoFallback = ""
    bgFallback = itemBg
    if bgFallback = "" or bgFallback = background or bgFallback = item.HDPosterUrl then bgFallback = hubBg
    if bgFallback = background then bgFallback = ""
    if item.videoId <> "" and item.episodeLabel <> "" then metaLine = item.metaLine
    if item.hasField("badge") and item.badge <> "" then metaLine = Cw_HeroLine(item, meta)
    if not Bool_Of(St_Pref("homeRatings"), true) then rating = ""
    data = { title: title, logo: Img_Sized(logo, "w500"), logoFallback: Img_Sized(logoFallback, "w500"), background: Img_Sized(background, "w1280"), backgroundFallback: Img_Sized(bgFallback, "w1280"), rating: rating, metaLine: metaLine, description: description }
    if m.page = "home" and item.metaId <> ""
        data.logoGraceKey = item.itemType + ":" + item.metaId
        data = TitleArt_Apply(data, TitleArt_Key(item.itemType, item.metaId))
    end if
    return data
end function

function Cw_HeroLine(item as object, meta as dynamic) as string
    parts = []
    episode = [item.kicker, item.subtitle]
    if item.subtitle = "" then episode = [item.kicker]
    first = episode.Join("  ·  ").Trim()
    if item.kicker = "" then first = TypeLabel(item.itemType)
    parts.Push(first)
    if meta <> invalid
        if type(meta.genres) = "roArray" and meta.genres.Count() > 0 and IsStr(meta.genres[0]) then parts.Push(meta.genres[0])
        year = Str_Of(meta.releaseInfo)
        if Len(year) >= 4 then parts.Push(Left(year, 4))
    end if
    parts.Push(UCase(item.badge))
    return parts.Join("  ·  ")
end function

function Meta_Line(kind as string, meta as object) as string
    parts = [TypeLabel(kind)]
    year = Str_Of(meta.releaseInfo)
    if year <> "" then parts.Push(year)
    if type(meta.genres) = "roArray" and meta.genres.Count() > 0 then parts.Push(meta.genres.Join(", "))
    runtime = Str_Of(meta.runtime)
    if runtime <> "" then parts.Push(runtime)
    return parts.Join("  ·  ")
end function

sub onHeroTimer()
    item = m.heroItem
    if item = invalid or item.itemType = "folder" then return
    if m.detailsOpen or m.player.visible then return
    if not m.hero.visible then return
    if m.metaCache[item.metaId] <> invalid then return
    if m.heroTask <> invalid then return
    if m.prefetchTask <> invalid and m.prefetchTask.metaId = item.metaId then return
    if m.manifests.Count() = 0 and Left(item.metaId, 2) <> "tt" and LCase(Left(item.metaId, 5)) <> "tmdb:"
        m.hero.data = HomeArt_Data(item, heroData(item, invalid))
        return
    end if
    m.heroTask = CreateObject("roSGNode", "MetaTask")
    m.heroTask.manifests = m.manifests
    m.heroTask.kind = item.itemType
    m.heroTask.metaId = item.metaId
    m.heroTask.observeField("meta", "onHeroMeta")
    m.heroTask.observeField("state", "onHeroTaskState")
    m.heroTask.control = "RUN"
end sub

sub onHeroMeta(event as object)
    task = event.getRoSGNode()
    meta = task.meta
    if meta = invalid
        if m.heroItem <> invalid and m.heroItem.metaId = task.metaId then m.hero.data = HomeArt_Data(m.heroItem, heroData(m.heroItem, invalid))
        return
    end if
    cacheMeta(task.metaId, meta)
    if m.heroItem <> invalid and m.heroItem.metaId = task.metaId
        m.hero.data = HomeArt_Data(m.heroItem, heroData(m.heroItem, meta))
    end if
end sub

sub onHeroTaskState(event as object)
    task = event.getRoSGNode()
    if m.heroTask = invalid or not task.isSameNode(m.heroTask) then return
    state = LCase(Str_Of(event.getData()))
    if state <> "stop" and state <> "done" then return
    m.heroTask = invalid
    if m.detailsOpen or m.player.visible or not m.hero.visible then return
    item = m.heroItem
    if item <> invalid and item.metaId <> task.metaId and m.metaCache[item.metaId] = invalid
        m.heroTimer.control = "stop"
        m.heroTimer.control = "start"
    end if
end sub

sub cacheMeta(id as string, meta as object)
    if m.metaCacheCount > 80
        m.metaCache = {}
        m.metaCacheCount = 0
    end if
    if m.metaCache[id] = invalid then m.metaCacheCount = m.metaCacheCount + 1
    m.metaCache[id] = meta
end sub

sub showBusy(text as string)
    m.busy = true
    m.loadingText.text = text
    m.loadingHint.visible = true
    m.loading.visible = true
    m.spinner.control = "start"
end sub

sub hideBusy()
    m.busy = false
    m.loading.visible = false
    m.spinner.control = "stop"
end sub

sub cancelBusy()
    m.cloudTask = invalid
    if not Bool_Of(m.folderPaged, false) then m.folderTask = invalid
    m.metaTask = invalid
    m.streamTask = invalid
    m.importTask = invalid
    m.autoPlay = false
    m.autoTimer.control = "stop"
    if m.ctx <> invalid and m.ctx.DoesExist("decided") then m.ctx.decided = true
    if m.player.visible and m.playerVideo.state <> "playing" and m.playerVideo.state <> "paused"
        hideBusy()
        closePlayer(false)
        return
    end if
    m.searchFocus = "keyboard"
    m.searchRoot = CreateObject("roSGNode", "ContentNode")
    hideBusy()
    focusCurrent()
end sub

' Build 131: launch beacon and deep links, required by the Roku store.
' Adapted from NuvioTVSmart-Roku 0.2.1 (GPL-3.0); see SOURCE-AND-LICENSE.txt.
sub Launch_Done()
    if Bool_Of(m.launchDone, false) then return
    m.launchDone = true
    m.top.signalBeacon("AppLaunchComplete")
    print "[Launch] AppLaunchComplete"
end sub

sub onDeepLink()
    info = m.top.deepLink
    if type(info) <> "roAssociativeArray" or Str_Any(info.contentId).Trim() = "" then return
    m.pendingDeep = info
    m.deepWait = 0
    if m.deepTimer = invalid
        m.deepTimer = m.top.createChild("Timer")
        m.deepTimer.duration = 0.5
        m.deepTimer.repeat = true
        m.deepTimer.observeField("fire", "Deep_Try")
    end if
    print "[DeepLink] received type="; Str_Any(info.mediaType)
    m.deepTimer.control = "start"
end sub

' Waits for login, profile, PIN and any open dialog, then opens the details page. Never plays by itself.
sub Deep_Try()
    d = m.pendingDeep
    if d = invalid
        m.deepTimer.control = "stop"
        return
    end if
    if m.auth.visible or m.profiles.visible or m.pinPad.visible or not Bool_Of(m.homeLoaded, false) then return
    if m.busy or m.top.dialog <> invalid or m.sheet.visible or m.ratePanel.visible or m.updatePrompt.visible or m.trackAuth.visible or m.partyPanel.visible or m.partyJoin.visible or m.trailerOpen then return
    ' The details need the addon list; without addons, go on after 15 seconds.
    if m.manifests.Count() = 0 and m.deepWait < 30
        m.deepWait = m.deepWait + 1
        return
    end if
    m.pendingDeep = invalid
    m.deepTimer.control = "stop"
    if m.ambient.active then Ambient_Close()
    if m.player.visible then closePlayer(true)
    if m.streamsOpen then closeStreams(false)
    if m.settingsOpen then closeSettings()
    m.stack.Clear()
    m.list.visible = false
    closeDetails(false)
    m.area = "page"
    if m.page <> "home" then showPage("home")

    id = Str_Any(d.contentId).Trim()
    mediaType = LCase(Str_Any(d.mediaType))
    base = id
    parts = id.Split(":")
    if parts.Count() >= 3 and Left(id, 2) = "tt" then base = parts[0]
    kind = "movie"
    if mediaType = "series" or mediaType = "season" or mediaType = "episode" or base <> id then kind = "series"
    item = CreateObject("roSGNode", "ContentNode")
    item.title = ""
    item.addFields({ itemType: kind, metaId: base, videoId: "", background: "", metaLine: "", episodeLabel: "", progress: 0.0, logo: "", rating: "", fallback: "", portrait: "" })
    print "[DeepLink] opening "; kind; " "; base
    openDetails(item)
end sub

sub onExternalInput()
    info = m.top.externalInput
    if info = invalid then return
    if not St_AddAddon(info.addon_url) then return
    reloadWhenIdle()
end sub

sub reloadWhenIdle()
    if not overlayOpen() and not m.busy
        loadHome()
    else
        m.needsReload = true
        if m.stack.Count() > 0 and not m.player.visible then renderMenu(m.stack.Peek().focus)
    end if
end sub

sub onServerChanged()
    what = m.server.changed
    if what = "search"
        if m.player.visible then return
        m.stack.Clear()
        m.list.visible = false
        closeDetails(false)
        m.profiles.visible = false
        m.area = "page"
        showPage("search")
        m.keyboard.text = m.server.searchQuery
        runSearch(m.server.searchQuery)
        St_AddSearch(m.server.searchQuery)
        m.searchFocus = "results"
        return
    end if
    if what = "nuvioLogin"
        if m.auth.visible
            Auth_Approved()
            return
        end if
        Toast_Show(L("Sesión iniciada. Sincronizando con Nuvio..."))
        m.syncToast = true
        startQuietSync()
        return
    end if
    if what = "iptv"
        if m.livePage <> invalid then m.livePage.reload = true
        if m.settingsOpen then refreshSettings()
        return
    end if
    if what = "theme"
        applyTheme()
        refreshSettings()
        if m.stack.Count() > 0 and not m.player.visible then renderMenu(m.stack.Peek().focus)
        return
    end if
    reloadWhenIdle()
end sub

sub showKeyboard(kind as string, title as string, text as string, data as object)
    m.kbKind = kind
    m.kbData = data
    dlg = CreateObject("roSGNode", "KeyboardDialog")
    dlg.title = title
    dlg.buttons = [L("Aceptar"), L("Cancelar")]
    dlg.observeFieldScoped("buttonSelected", "onKeyboardButton")
    dlg.observeFieldScoped("wasClosed", "onDialogClosed")
    Gif_Hide()
    m.top.dialog = dlg
    dlg.text = text
    dlg.keyboard.textEditBox.maxTextLength = 600
    dlg.keyboard.textEditBox.cursorPosition = Len(text)
end sub

sub onKeyboardButton()
    dlg = m.top.dialog
    if dlg = invalid then return
    choice = dlg.buttonSelected
    text = Kb_Text(dlg)
    dlg.close = true
    if choice <> 0 then return
    if text = "" and m.kbKind <> "regex" and m.kbKind <> "customPoster" and m.kbKind <> "integKey" and m.kbKind <> "srvPass" and m.kbKind <> "debKey" and m.kbKind <> "cloudSearch" then return
    handleKeyboard(m.kbKind, text, m.kbData)
end sub

sub showMessage(title as string, text as string)
    hideBusy()
    Sheet_Open({ title: title, subtitle: text, items: [{ id: "ok", label: L("Aceptar") }] }, "message", invalid)
end sub

sub onMessageButton()
    if m.top.dialog <> invalid then m.top.dialog.close = true
    if Bool_Of(m.exitAfterDialog, false) then m.top.exitApp = true
end sub

sub onDialogClosed(event as object)
    closed = event.getRoSGNode()
    current = m.top.dialog
    if current <> invalid and not current.isSameNode(closed) then return
    m.top.dialog = invalid
    focusCurrent()
end sub

sub startImport(source as string)
    showBusy(L("Importando colección..."))
    m.importTask = CreateObject("roSGNode", "ImportTask")
    m.importTask.source = source
    m.importTask.observeField("added", "onImportDone")
    m.importTask.control = "RUN"
end sub

sub onImportDone(event as object)
    task = event.getRoSGNode()
    if m.importTask = invalid or not task.isSameNode(m.importTask) then return
    m.importTask = invalid
    hideBusy()
    added = task.added
    if added > 0
        m.needsReload = true
        if m.stack.Count() > 0 then renderMenu(m.stack.Peek().focus)
        countText = added.ToStr() + " addons"
        if added = 1 then countText = "1 addon"
        showMessage(L("Colección importada"), L("Se agregó ") + countText + L(". Los catálogos se recargan al volver al inicio."))
    else
        showMessage(L("Sin cambios"), L("No se encontraron addons nuevos en esa colección. Revisa que la dirección del .json sea correcta."))
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    Ambient_Poke()
    if m.ambient.active
        if press then Ambient_Close()
        return true
    end if
    if Bool_Of(m.immersiveOn, false)
        if press then Hero_EndImmersive()
        return true
    end if
    if not press then return false
    if key = "options" then Dbg_Log("scene key options focus=" + Focus_Path(m.top) + " watch=" + Bool_Of(m.liveWatchOn, false).ToStr())
    if key = "options" and m.livePage <> invalid and Bool_Of(m.liveWatchOn, false) and m.livePage.visible and not Bool_Of(m.settingsOpen, false) and m.top.dialog = invalid and not m.pinPad.visible and not overlayOpen()
        data = m.livePage.callFunc("Live_OptionsData", invalid)
        if type(data) = "roAssociativeArray" then Live_OptionsSheet(data)
        return true
    end if
    if m.livePage <> invalid and Bool_Of(m.liveWatchOn, false) and m.livePage.visible and not Bool_Of(m.settingsOpen, false) and m.top.dialog = invalid and not m.pinPad.visible and not overlayOpen() and not m.livePage.isInFocusChain()
        m.livePage.setFocus(true)
        return true
    end if
    if m.busy
        if key = "back" then cancelBusy()
        return true
    end if
    if key = "back" and m.profiles.visible and Bool_Of(m.homeLoaded, false)
        m.profiles.visible = false
        focusCurrent()
        return true
    end if
    if overlayOpen() then return false
    if m.area = "nav"
        if key = "back" and m.page <> "home"
            m.area = "page"
            if m.page = "folder" and Bool_Of(m.folderReturnLibrary, false)
                showPage("library")
            else
                showPage("home")
            end if
            return true
        end if
        if key = "options"
            openSettings()
            return true
        end if
        return false
    end if
    if m.page = "folder" and Bool_Of(m.folderPaged, false)
        if Folder_HeaderKey(key) then return true
    end if
    if key = "options"
        if m.page = "folder" and Bool_Of(m.folderPaged, false) and m.folderSources.Count() > 1
            Folder_Pick()
            return true
        end if
        Options_Open()
        return true
    end if
    if m.page = "search" then return searchKey(key)
    if m.page = "discover" then return Disc_Key(key)
    if m.page = "folder" and key = "back"
        m.area = "page"
        if Bool_Of(m.folderReturnLibrary, false)
            showPage("library")
        else
            showPage("home")
        end if
        return true
    end if
    if key = "left" or key = "back"
        focusNav()
        return true
    end if
    return false
end function

function activeRows() as dynamic
    if m.page = "home" then return m.homeRows
    if m.page = "library" or m.page = "folder" then return m.libraryRows
    if m.page = "search" then return m.searchRows
    if m.page = "discover" then return m.discoverRows
    return invalid
end function

sub onFocusCard()
    if Bool_Of(m.immersiveOn, false) then return
    hideExpanded()
    if m.ui = invalid or m.page = "library" or m.page = "search" or m.page = "discover" then return
    if not m.ui.expandOn and not m.ui.expandTrailer then return
    m.expandTimer.duration = m.ui.expandDelay
    m.expandTimer.control = "start"
end sub

sub hideExpanded()
    m.expandTimer.control = "stop"
    m.cardTask = invalid
    m.cardItem = invalid
    if Bool_Of(m.heroTrailerOn, false)
        m.heroTrailerOn = false
        m.hero.trailer = {}
    end if
    if Bool_Of(m.immersiveOn, false) then Rows_Restore()
    if m.expanded.open then m.expanded.open = false
    if m.expandRows <> invalid
        m.expandRows.focusBitmapBlendColor = "0xFFFFFFFF"
        m.expandRows = invalid
    end if
end sub

sub onExpandTimer()
    card = m.global.focusCard
    if card = invalid or m.busy or m.area <> "page" or overlayOpen() then return
    if not card.itemHasFocus then return
    rows = activeRows()
    if rows = invalid or not rows.isInFocusChain() then return
    item = card.itemContent
    if item = invalid then return
    if item.hasField("heroCard") then return
    if item.itemType = "folder" or item.itemType = "seeall" or m.page = "library" or m.page = "search" or m.page = "discover" then return
    focus = rows.rowItemFocused
    if type(focus) = "roArray" and focus.Count() > 0 and rows.content <> invalid
        row = rows.content.getChild(focus[0])
        if Cw_IsRow(row) then return
    end if
    meta = m.metaCache[item.metaId]
    m.cardItem = item
    expand = m.ui.expandOn and not (m.page = "home" and Home_Grid()) and not (m.page = "folder" and Bool_Of(m.libraryGrid, false))
    heroOk = m.page <> "home" or Home_Mode() = "modern"
    m.trailerToHero = heroOk and (m.ui.trailerTarget <> "card" or not expand)
    if expand then openExpanded(rows, item, meta)
    if m.ui.expandTrailer and (m.trailerToHero or expand) then startCardTrailer(item, meta)
end sub

sub openExpanded(rows as object, item as object, meta as dynamic)
    rect = Rows_FocusRect(rows)
    if rect = invalid then return
    h = rect.h
    toW = Int(rect.w * 2.66)
    x = rect.x
    if x + toW > 1880 then x = 1880 - toW
    hd = heroData(item, meta)
    background = hd.background
    if background = "" and Left(item.metaId, 2) = "tt" then background = Img_Background(item.metaId)
    parent = item.getParent()
    m.global.expandRow = parent
    idx = -1
    if item.hasField("idx")
        idx = item.idx
    else if parent <> invalid
        for i = 0 to parent.getChildCount() - 1
            if parent.getChild(i).isSameNode(item) then idx = i
        end for
    end if
    m.global.expandIndex = idx
    m.expanded.data = { x: x, y: rect.y, h: h, fromW: rect.w, toW: toW, background: background, logo: Logo_Local(Img_Sized(Str_Of(hd.logo), "w500")), title: hd.title }
    m.expanded.open = true
    m.expandRows = rows
    rows.focusBitmapBlendColor = "0xFFFFFF00"
end sub

function Rows_FocusRect(rows as object) as dynamic
    focus = rows.rowItemFocused
    if type(focus) <> "roArray" or focus.Count() < 2 then return invalid
    row = focus[0]
    size = Arr_At(rows.rowItemSize, row)
    if type(size) <> "roArray" or size.Count() < 2 then return invalid
    offset = Arr_At(rows.rowLabelOffset, row)
    gap = 0
    if type(offset) = "roArray" and offset.Count() > 1 then gap = offset[1]
    shift = Arr_At(rows.focusXOffset, row)
    if shift = invalid then shift = 0
    x = 0
    y = 0
    node = rows
    while node <> invalid
        t = node.translation
        if type(t) = "roArray" and t.Count() > 1
            x = x + t[0]
            y = y + t[1]
        end if
        node = node.getParent()
    end while
    return { x: x + shift, y: y + Rows_LabelHeight(rows) + gap, w: size[0], h: size[1] }
end function

function Arr_At(list as dynamic, index as integer) as dynamic
    if type(list) <> "roArray" or list.Count() = 0 then return invalid
    if index >= list.Count() then index = list.Count() - 1
    if index < 0 then index = 0
    return list[index]
end function

function Rows_LabelHeight(rows as object) as integer
    if m.rowLabelH <> invalid then return m.rowLabelH
    h = 36
    probe = CreateObject("roSGNode", "Label")
    if rows.rowLabelFont <> invalid then probe.font = rows.rowLabelFont
    probe.text = "Ág"
    r = probe.boundingRect()
    if r <> invalid and r.height > 10 and r.height < 90 then h = Int(r.height)
    m.rowLabelH = h
    return h
end function

sub startCardTrailer(item as object, meta as dynamic)
    imdb = ""
    if Left(item.metaId, 2) = "tt" then imdb = item.metaId.Split(":")[0]
    task = CreateObject("roSGNode", "TrailerTask")
    if meta <> invalid
        if Str_Of(meta.imdb) <> "" then imdb = meta.imdb
        task.localYt = meta.trailerLocal
        ' Sem som o idioma nao importa: so procura o dublado quando o trailer toca com audio.
        if not Bool_Of(m.ui.expandMuted, true)
            task.title = Str_Of(meta.name)
            task.year = Left(Str_Any(meta.releaseInfo), 4)
        end if
        task.ytIds = meta.trailerYt
        task.urls = meta.trailerUrls
    end if
    if imdb = "" and meta = invalid then return
    task.imdb = imdb
    task.kind = Str_Of(item.itemType)
    task.tag = item.metaId
    task.observeField("result", "onCardTrailer")
    task.control = "RUN"
    m.cardTask = task
end sub

sub onCardTrailer(event as object)
    task = event.getRoSGNode()
    if m.cardTask = invalid or not task.isSameNode(m.cardTask) then return
    m.cardTask = invalid
    r = task.result
    if r = invalid or Str_Of(r.url) = "" or m.cardItem = invalid then return
    if m.cardItem.metaId <> task.tag then return
    if m.trailerToHero
        if m.busy or m.area <> "page" or overlayOpen() then return
        m.heroTrailerOn = true
        m.hero.muted = m.ui.expandMuted
        full = {}
        full.Append(r)
        full.full = true
        m.hero.trailer = full
        return
    end if
    if not m.expanded.open then return
    m.expanded.muted = m.ui.expandMuted
    m.expanded.trailer = r
end sub

function Kb_Text(dlg as object) as string
    text = ""
    if dlg.hasField("text") then text = Str_Of(dlg.text)
    kb = invalid
    if dlg.hasField("keyboard") then kb = dlg.keyboard
    if text = "" and kb <> invalid
        if kb.hasField("text") then text = Str_Of(kb.text)
        if text = "" and kb.hasField("textEditBox") and kb.textEditBox <> invalid then text = Str_Of(kb.textEditBox.text)
    end if
    return text.Trim()
end function

function HomeArt_Enabled(item as object) as boolean
    if m.page <> "home" or item = invalid then return false
    if LCase(Left(Tmdb_Lang(), 2)) <> "pt" then return false
    return TitleArt_Key(item.itemType, item.metaId) <> ""
end function

function HomeArt_CatalogLogo(item as object) as string
    url = Str_Of(item.logo)
    lower = LCase(url)
    if Left(lower, 7) <> "http://" and Left(lower, 8) <> "https://" then return ""
    ' Metahub is a generic fallback, not proof of Portuguese artwork.
    if Instr(1, lower, "images.metahub.space/logo/") > 0 then return ""
    if Right(lower.Split("?")[0], 4) = ".svg" then return ""
    return Img_Sized(url, "w500")
end function

function HomeArt_Data(item as object, data as object) as object
    if not HomeArt_Enabled(item) then return data
    key = TitleArt_Key(item.itemType, item.metaId)
    ' Keep the title and art from the same catalog item. A metadata refresh
    ' may change the synopsis/background, but never select another logo.
    data.logoGraceKey = key
    data.logoLocalized = false
    data.logoTextOnly = false
    data.logoFallback = ""
    title = Str_Of(item.title)
    if title <> "" then data.title = title
    data.logo = HomeArt_CatalogLogo(item)
    if data.logo <> "" then return data
    if m.homeArtCache = invalid then return data
    art = m.homeArtCache[key]
    if type(art) <> "roAssociativeArray" then return data
    if Str_Of(art.logo) <> ""
        ' Explicit image-language proof, or a matching title from the
        ' localized catalog, can fill an empty artwork slot. Unknown foreign
        ' replacements never overwrite an existing catalog logo.
        if Bool_Of(art.verifiedLanguage, false) or (title <> "" and LCase(title.Trim()) = LCase(Str_Of(art.title).Trim()))
            data.logo = Img_Sized(Str_Of(art.logo), "w500")
            if title = "" then data.title = Str_Of(art.title)
        end if
    end if
    return data
end function

function TitleArt_Key(kind as string, id as string) as string
    if kind <> "movie" and kind <> "series" then return ""
    if not CreateObject("roRegex", "^(tt[0-9]+|tmdb:[0-9]+)$", "").IsMatch(id) then return ""
    return St_ActiveProfile().id + "|" + Tmdb_Lang() + "|" + kind + "|" + id
end function

function TitleArt_Apply(data as object, key as string) as object
    if key = "" or m.titleArtCache = invalid then return data
    art = m.titleArtCache[key]
    if type(art) <> "roAssociativeArray" then return data
    if Str_Of(art.title) <> "" then data.title = art.title
    if Str_Of(art.logo) <> ""
        data.logo = Img_Sized(art.logo, "w500")
        data.logoFallback = ""
        data.logoLocalized = true
        data.logoTextOnly = false
    else if Bool_Of(art.textOnly, false)
        data.logo = ""
        data.logoFallback = ""
        data.logoLocalized = true
        data.logoTextOnly = true
    end if
    return data
end function

sub TitleArt_Start(scope as string, kind as string, id as string, key as string)
    if key = "" then return
    if m.titleArtCache = invalid then m.titleArtCache = {}
    homePt = scope = "home" and LCase(Left(Tmdb_Lang(), 2)) = "pt"
    if homePt
        if m.homeArtCache = invalid then m.homeArtCache = {}
        if m.homeArtCache.DoesExist(key) then return
    else
        if m.titleArtCache.DoesExist(key) then return
    end if
    task = m.titleArtHomeTask
    if scope = "detail" then task = m.titleArtDetailTask
    if task <> invalid
        if task.requestKey = key then return
        task.unobserveField("result")
        task.control = "STOP"
    end if
    task = CreateObject("roSGNode", "TitleArtTask")
    task.metaId = id
    task.kind = kind
    task.language = Tmdb_Lang()
    task.requestKey = key
    task.scope = scope
    task.observeField("result", "onTitleArt")
    if scope = "detail" then m.titleArtDetailTask = task else m.titleArtHomeTask = task
    task.control = "RUN"
end sub

sub onTitleArt(event as object)
    task = event.getRoSGNode()
    if task.scope = "detail"
        if m.titleArtDetailTask = invalid or not task.isSameNode(m.titleArtDetailTask) then return
        m.titleArtDetailTask = invalid
    else
        if m.titleArtHomeTask = invalid or not task.isSameNode(m.titleArtHomeTask) then return
        m.titleArtHomeTask = invalid
    end if
    key = task.requestKey
    if key <> TitleArt_Key(task.kind, task.metaId) then return
    art = task.result
    if type(art) <> "roAssociativeArray" then return
    if task.scope = "home" and LCase(Left(task.language, 2)) = "pt"
        ' Cache empty/failed decisions too, to prevent repeated network work.
        if m.homeArtCache = invalid or m.homeArtCache.Count() >= 160 then m.homeArtCache = {}
        m.homeArtCache[key] = art
        if m.page = "home" and m.heroItem <> invalid
            if TitleArt_Key(m.heroItem.itemType, m.heroItem.metaId) = key and HomeArt_CatalogLogo(m.heroItem) = ""
                m.hero.data = HomeArt_Data(m.heroItem, m.hero.data)
            end if
        end if
        return
    end if
    if Str_Of(art.title) = "" and Str_Of(art.logo) = "" and not Bool_Of(art.textOnly, false) then return
    if m.titleArtCache = invalid or m.titleArtCache.Count() >= 160 then m.titleArtCache = {}
    m.titleArtCache[key] = art
    if m.page = "home" and m.heroItem <> invalid
        if TitleArt_Key(m.heroItem.itemType, m.heroItem.metaId) = key
            ' Detail lookups must not supersede the Home Portuguese selection.
            if not HomeArt_Enabled(m.heroItem) then m.hero.data = TitleArt_Apply(m.hero.data, key)
        end if
    end if
    if m.detailsOpen and m.ctx <> invalid
        if Str_Of(m.ctx.titleArtKey) = key and m.details.data <> invalid
            m.details.data = TitleArt_Apply(m.details.data, key)
        end if
    end if
end sub

sub Logo_Start(item as object)
    if m.logoTask <> invalid
        if m.logoTask.metaId = item.metaId then return
        m.logoTask.unobserveField("logo")
        m.logoTask.control = "STOP"
    end if
    m.logoTask = CreateObject("roSGNode", "LogoTask")
    m.logoTask.kind = item.itemType
    m.logoTask.metaId = item.metaId
    m.logoTask.observeField("logo", "onLogoFound")
    m.logoTask.control = "RUN"
end sub

sub onLogoFound(event as object)
    task = event.getRoSGNode()
    id = task.metaId
    logo = task.logo
    if m.logoTask <> invalid and task.isSameNode(m.logoTask) then m.logoTask = invalid
    if m.logoCache = invalid then m.logoCache = {}
    if m.logoCache.Count() > 300 then m.logoCache = {}
    m.logoCache[id] = logo
    item = m.heroItem
    if item = invalid or item.metaId <> id or m.metaCache[id] <> invalid then return
    d = heroData(item, invalid)
    m.hero.data = HomeArt_Data(item, d)
end sub

sub Update_Start()
    m.updateTask = CreateObject("roSGNode", "UpdateTask")
    m.updateTask.lang = Str_Of(m.global.uiLang)
    m.updateTask.seen = Str_Of(St_Get("updateSeen", ""))
    m.updateTask.observeField("result", "onUpdateResult")
    m.updateTask.control = "RUN"
end sub

sub onUpdateResult()
    r = m.updateTask.result
    m.updateTask = invalid
    if type(r) <> "roAssociativeArray" or Str_Of(r.version) = "" then return
    m.updateInfo = r
    m.updateTimer = CreateObject("roSGNode", "Timer")
    m.updateTimer.duration = 2
    m.updateTimer.repeat = true
    m.updateTimer.observeField("fire", "onUpdateTimer")
    m.updateTimer.control = "start"
    onUpdateTimer()
end sub

sub onUpdateTimer()
    if m.updateInfo = invalid or m.updatePrompt.visible then return
    if overlayOpen() or m.top.dialog <> invalid or m.page <> "home" then return
    m.updateTimer.control = "stop"
    m.updatePrompt.info = m.updateInfo
    m.updatePrompt.visible = true
    m.updatePrompt.setFocus(true)
end sub

sub onUpdateEvent()
    if m.updateInfo <> invalid then St_Set("updateSeen", Str_Of(m.updateInfo.tag))
    m.updateInfo = invalid
    m.updatePrompt.visible = false
    focusCurrent()
end sub

sub onHeroImmersive()
    if not m.hero.immersive
        Rows_Restore()
        return
    end if
    if Bool_Of(m.immersiveOn, false) then return
    if m.page <> "home" or m.area <> "page" or overlayOpen() or m.busy or not m.homeRows.isInFocusChain()
        Hero_EndImmersive()
        return
    end if
    m.immersiveOn = true
    Gif_Hide()
    m.expandTimer.control = "stop"
    m.homeRows.opacity = 0
    m.expanded.opacity = 0
    m.nav.opacity = 0
    m.top.setFocus(true)
end sub

sub Hero_EndImmersive()
    m.heroTrailerOn = false
    m.hero.trailer = {}
    Rows_Restore()
end sub

sub Rows_Restore()
    was = Bool_Of(m.immersiveOn, false)
    m.immersiveOn = false
    m.homeRows.opacity = 1
    m.expanded.opacity = 1
    m.nav.opacity = 1
    if was and (m.top.hasFocus() or m.hero.hasFocus()) then focusCurrent()
end sub

sub Progress_Soon()
    integ = St_Integrations()
    if integ.nuvioAccess = "" and Track_CwSource(integ) = "" and Track_LibSource(integ) = "" then return
    m.progressSoon.control = "stop"
    m.progressSoon.control = "start"
end sub

sub onProgressTimer()
    if m.accountTask <> invalid or m.pushTask <> invalid or m.progressTask <> invalid then return
    if m.player.visible or m.busy then return
    integ = St_Integrations()
    if integ.nuvioAccess = "" and Track_CwSource(integ) = "" and Track_LibSource(integ) = "" then return
    m.progressTask = CreateObject("roSGNode", "AccountTask")
    m.progressTask.mode = "nuvioProgress"
    m.progressTask.observeField("result", "onProgressRefreshed")
    m.progressTask.control = "RUN"
end sub

sub onProgressRefreshed(event as object)
    task = event.getRoSGNode()
    if m.progressTask = invalid or not task.isSameNode(m.progressTask) then return
    m.progressTask = invalid
    r = task.result
    if r = invalid or not Bool_Of(r.ok, false) then return
    m.watchedCache = invalid
    refreshContinueRow()
    if m.page = "library" then buildLibrary()
end sub

sub Ambient_Poke()
    if m.ambientClock <> invalid then m.ambientClock.Mark()
end sub

function Ambient_Allowed() as boolean
    if not Bool_Of(St_Pref("ambientOn"), false) then return false
    if not Bool_Of(m.homeLoaded, false) or m.busy or Bool_Of(m.immersiveOn, false) then return false
    if m.top.dialog <> invalid or overlayOpen() then return false
    pages = { home: true, library: true, folder: true, search: true, discover: true }
    return pages.DoesExist(Str_Of(m.page))
end function

sub onAmbientTimer()
    if m.ambient.active then return
    if not Ambient_Allowed()
        Ambient_Poke()
        return
    end if
    minutes = ToInt(St_Pref("ambientMinutes"), 5)
    if minutes < 1 then minutes = 1
    if m.ambientClock.TotalSeconds() < minutes * 60 then return
    slides = Ambient_Slides()
    if slides.Count() = 0
        Ambient_Poke()
        return
    end if
    hideExpanded()
    if Bool_Of(m.heroTrailerOn, false)
        m.heroTrailerOn = false
        m.hero.trailer = {}
    end if
    Gif_Hide()
    m.ambient.slides = slides
    m.ambient.active = true
end sub

sub Ambient_Close()
    if not m.ambient.active then return
    m.ambient.active = false
    Ambient_Poke()
    focusCurrent()
end sub

function Ambient_Slides() as object
    root = m.homeRows.content
    groups = []
    order = []
    if root <> invalid
        for i = 0 to root.getChildCount() - 1
            row = root.getChild(i)
            if not Cw_IsRow(row)
                key = Home_RowKey(row)
                cut = Instr(1, key, "#")
                if cut > 0 then key = Left(key, cut - 1)
                index = -1
                for j = 0 to order.Count() - 1
                    if order[j] = key then index = j
                end for
                if index < 0 and order.Count() < 3
                    order.Push(key)
                    groups.Push([])
                    index = order.Count() - 1
                end if
                if index >= 0
                    for k = 0 to row.getChildCount() - 1
                        item = row.getChild(k)
                        if groups[index].Count() < 10 and item.itemType <> "folder" and item.itemType <> "seeall" then groups[index].Push(item)
                    end for
                end if
            end if
        end for
    end if
    picked = []
    seen = {}
    for n = 0 to 9
        for each g in groups
            if n < g.Count() and picked.Count() < 30
                item = g[n]
                id = Str_Of(item.metaId)
                if id = "" or not seen.DoesExist(id)
                    seen[id] = true
                    slide = Ambient_Slide(item)
                    if slide <> invalid then picked.Push(slide)
                end if
            end if
        end for
    end for
    for i = picked.Count() - 1 to 1 step -1
        j = Rnd(i + 1) - 1
        tmp = picked[i]
        picked[i] = picked[j]
        picked[j] = tmp
    end for
    return picked
end function

function Ambient_Slide(item as object) as dynamic
    meta = invalid
    if m.metaCache <> invalid then meta = m.metaCache[Str_Of(item.metaId)]
    background = Str_Of(item.background)
    if background = "" and meta <> invalid then background = Str_Of(meta.background)
    if background = "" and Left(Str_Of(item.metaId), 2) = "tt" then background = Img_Background(item.metaId)
    if background = "" then return invalid
    logo = Str_Of(item.logo)
    if meta <> invalid and Str_Of(meta.logo) <> "" then logo = meta.logo
    if logo = "" and Left(Str_Of(item.metaId), 2) = "tt" then logo = Img_Logo(item.metaId)
    if m.logoCache <> invalid and Str_Of(m.logoCache[item.metaId]) <> "" then logo = m.logoCache[item.metaId]
    genres = []
    if meta <> invalid and type(meta.genres) = "roArray"
        for each g in meta.genres
            if IsStr(g) and genres.Count() < 3 then genres.Push(g)
        end for
    end if
    return { background: Img_Sized(Str_Of(background), "w1280"), logo: Img_Sized(Str_Of(logo), "w500"), title: Str_Of(item.title), genres: genres.Join("  •  ") }
end function

function Gif_Bind() as boolean
    if m.gifArt <> invalid then return true
    art = m.top.findNode("gifArt")
    layer = m.top.findNode("gifLayer")
    if art = invalid or layer = invalid then return false
    m.gifArt = art
    m.gifLayer = layer
    m.gifRing = m.top.findNode("gifRing")
    m.gifRing.uri = Ring_Uri()
    return true
end function

sub onGifCard()
    Gif_Bind()
    Gif_Hide()
    if m.gifArt = invalid or m.global.gifCard = invalid or m.global.gifUrl = "" then return
    m.gifTimer.control = "stop"
    m.gifTimer.control = "start"
end sub

sub Gif_Hide()
    m.gifTimer.control = "stop"
    m.gifWait.control = "stop"
    m.gifTick.control = "stop"
    m.gifLayer.visible = false
    Gif_CardArt(true)
    if m.gifUrl <> ""
        for each p in m.gifPosters
            p.unobserveField("loadStatus")
            p.uri = ""
            p.visible = false
        end for
        m.gifUrl = ""
    end if
end sub

sub Gif_Show()
    Gif_Bind()
    card = m.global.gifCard
    url = m.global.gifUrl
    if m.gifArt = invalid or card = invalid or url = "" or overlayOpen() or m.top.dialog <> invalid then return
    w = Int(card.width)
    h = Int(card.height)
    if w <= 0 or h <= 0 then return
    spot = Gif_Spot(card)
    if spot = invalid then return
    m.gifLayer.translation = spot
    m.gifArt.translation = [3, 3]
    m.gifRing.width = w + Ring_Pad()
    m.gifRing.height = h
    m.gifRing.blendColor = m.accent
    Mask_Caps(m.top.findNode("gifCaps"), w, h, 22, "0x0C0C0FFF", true)
    low = LCase(url)
    if Instr(1, low, "giphy.com") > 0 and Instr(1, low, ".mp4") > 0 then url = url.Replace(".mp4", ".gif")
    if Instr(1, LCase(url), ".mp4") > 0 then return
    m.gifUrl = url
    m.gifSize = [w - 6, h - 6]
    m.gifStage = 0
    if Instr(1, LCase(url), "postimg.cc") > 0 then m.gifStage = 1
    Gif_Load()
end sub

function Gif_FrameCount() as integer
    return 30
end function

function Gif_FrameUrl(index as integer) as string
    w = m.gifSize[0].ToStr()
    h = m.gifSize[1].ToStr()
    source = m.gifUrl
    if m.gifStage = 1 then source = "https://external-content.duckduckgo.com/iu/?u=" + m.gifUrl.EncodeUriComponent()
    return "https://wsrv.nl/?url=" + source.EncodeUriComponent() + "&w=" + w + "&h=" + h + "&fit=cover&output=jpg&q=82&n=1&page=" + index.ToStr()
end function

sub Gif_Load()
    m.gifWait.control = "stop"
    m.gifTick.control = "stop"
    m.gifPlayed = false
    m.gifEnd = Gif_FrameCount()
    m.gifShown = -1
    m.gifState = {}
    while m.gifPosters.Count() < Gif_FrameCount()
        p = m.gifArt.createChild("Poster")
        p.loadDisplayMode = "scaleToZoom"
        p.visible = false
        m.gifPosters.Push(p)
    end while
    for i = 0 to Gif_FrameCount() - 1
        p = m.gifPosters[i]
        p.unobserveField("loadStatus")
        p.visible = false
        p.uri = ""
        p.width = m.gifSize[0]
        p.height = m.gifSize[1]
        p.loadWidth = m.gifSize[0]
        p.loadHeight = m.gifSize[1]
        if not p.hasField("frame") then p.addField("frame", "integer", false)
        p.frame = i
        p.observeField("loadStatus", "onGifFrame")
        p.uri = Gif_FrameUrl(i)
    end for
    m.gifLastState = "0/" + Gif_FrameCount().ToStr() + " (" + m.gifStage.ToStr() + ")"
    m.gifWait.control = "start"
end sub

sub onGifFrame(event as object)
    p = event.getRoSGNode()
    if m.gifUrl = "" then return
    i = p.frame
    st = event.getData()
    if st = "ready"
        m.gifState[i.ToStr()] = true
    else if st = "failed"
        if i = 0
            Gif_Next()
            return
        end if
        if i < m.gifEnd then m.gifEnd = i
    else
        return
    end if
    ready = Gif_Ready()
    m.gifLastState = ready.ToStr() + "/" + m.gifEnd.ToStr() + " (" + m.gifStage.ToStr() + ")"
    if m.gifPlayed then return
    if ready >= m.gifEnd or ready >= 8 then Gif_Start()
end sub

sub Gif_Start()
    m.gifPlayed = true
    m.gifWait.control = "stop"
    m.gifLayer.visible = m.global.gifCard <> invalid and not overlayOpen()
    if not m.gifLayer.visible then return
    Gif_CardArt(false)
    onGifTick()
    if Gif_Ready() > 1 then m.gifTick.control = "start"
end sub

function Gif_Ready() as integer
    n = 0
    while n < m.gifEnd and m.gifState.DoesExist(n.ToStr())
        n = n + 1
    end while
    return n
end function

sub onGifTick()
    if m.gifUrl = "" then return
    count = Gif_Ready()
    if count < 1 then return
    nextFrame = m.gifShown + 1
    if nextFrame >= count then nextFrame = 0
    if nextFrame = m.gifShown then return
    m.gifPosters[nextFrame].visible = true
    if m.gifShown >= 0 then m.gifPosters[m.gifShown].visible = false
    m.gifShown = nextFrame
end sub

sub onGifWait()
    if m.gifArt = invalid or m.gifUrl = "" then return
    if m.gifPlayed then return
    if Gif_Ready() > 0
        m.gifEnd = Gif_Ready()
        Gif_Start()
        return
    end if
    Gif_Next()
end sub

sub Gif_Next()
    if m.gifUrl = "" then return
    if m.gifStage >= 1
        m.gifLastState = "error (" + m.gifStage.ToStr() + ")"
        m.gifWait.control = "stop"
        m.gifLayer.visible = false
        Gif_CardArt(true)
        return
    end if
    m.gifStage = m.gifStage + 1
    Gif_Load()
end sub

function Gif_Spot(card as object) as dynamic
    rows = activeRows()
    if rows = invalid or not rows.hasFocus()
        rows = card.getParent()
        while rows <> invalid and rows.subtype() <> "RowList"
            rows = rows.getParent()
        end while
    end if
    if rows = invalid then return invalid
    focus = rows.rowItemFocused
    if type(focus) <> "roArray" or focus.Count() < 2 then return invalid
    x = 0
    y = 0
    node = rows
    while node <> invalid
        t = node.translation
        if type(t) = "roArray" and t.Count() > 1
            x = x + t[0]
            y = y + t[1]
        end if
        node = node.getParent()
    end while
    shift = Arr_At(rows.focusXOffset, focus[0])
    if shift <> invalid then x = x + shift
    if rows.rowFocusAnimationStyle = "floatingFocus"
        gap = Arr_At(rows.rowItemSpacing, focus[0])
        space = 0
        if type(gap) = "roArray" and gap.Count() > 0 then space = gap[0]
        x = x + focus[1] * (card.width + space)
    end if
    label = Arr_At(rows.showRowLabel, focus[0])
    if label = invalid or label = true
        y = y + Rows_LabelHeight(rows)
        offset = Arr_At(rows.rowLabelOffset, focus[0])
        if type(offset) = "roArray" and offset.Count() > 1 then y = y + offset[1]
    end if
    return [x, y]
end function

sub Gif_CardArt(show as boolean)
    if show
        if m.gifHidden <> invalid then m.gifHidden.opacity = 1
        m.gifHidden = invalid
        return
    end if
    card = m.global.gifCard
    if card = invalid then return
    art = card.findNode("art")
    if art = invalid then return
    if m.gifHidden <> invalid and not m.gifHidden.isSameNode(art) then m.gifHidden.opacity = 1
    art.opacity = 0
    m.gifHidden = art
end sub

function Focus_Path(node as object) as string
    out = []
    cur = node.focusedChild
    depth = 0
    while cur <> invalid and depth < 12
        id = cur.id
        if id = "" then id = cur.subtype()
        out.Push(id)
        if cur.isSameNode(cur.focusedChild) then exit while
        cur = cur.focusedChild
        depth = depth + 1
    end while
    if out.Count() = 0 then return "none"
    return out.Join(">")
end function

