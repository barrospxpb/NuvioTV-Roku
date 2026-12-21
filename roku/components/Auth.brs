function Auth_ShouldGate() as boolean
    if St_Integrations().nuvioAccess <> "" then return false
    ' Perfis da conta sem sessao: pede para entrar. Sem isto, os que tem PIN abririam sem pedir.
    for each p in St_Profiles()
        if Left(Str_Of(p.id), 1) = "n" and St_Integrations().nuvioUrl + Config_NuvioServer() <> "" then return true
    end for
    ' Quem ja usava o app sem conta (perfil criado na TV) continua entrando.
    if Bool_Of(St_Get("authSeen", false), false) then return false
    return St_Integrations().nuvioUrl <> "" or Config_NuvioServer() <> ""
end function

sub Auth_Open(mode as string)
    m.auth.mode = mode
    url = Net_ServerUrl()
    hint = ""
    if url <> "" then hint = L("Sin cuenta también puedes agregar addons desde tu celular en {url} o desde Ajustes en esta TV.").Replace("{url}", url)
    m.auth.hint = hint
    m.auth.visible = true
    m.auth.setFocus(true)
    Auth_StartQr()
end sub

sub Auth_Close()
    m.loginTimer.control = "stop"
    m.login = invalid
    m.loginPoll = invalid
    m.authProfileTask = invalid
    m.auth.visible = false
    m.auth.qr = ""
end sub

' Sai da conta e vai direto para a tela do QR code, como numa instalacao nova.
' Os dados locais ficam; ao reabrir o app sem entrar, a tela do QR aparece de novo.
sub Auth_Logout()
    ' Uma sincronizacao em andamento poderia gravar a sessao antiga de volta.
    m.pushTimer.control = "stop"
    for each name in ["accountTask", "pushTask", "progressTask", "libraryReadTask"]
        if m[name] <> invalid then m[name].control = "STOP"
        m[name] = invalid
    end for
    m.pendingSync = false
    m.quietSync = false
    m.syncToast = false
    integ = St_Integrations()
    integ.nuvioAccess = ""
    integ.nuvioRefresh = ""
    integ.nuvioEmail = ""
    St_SaveIntegrations(integ)
    ' Sem isto, a importacao da conta do Build 81 poderia entrar de novo sozinha.
    St_Set("legacyAccountMigrated", true)
    St_Set("authSeen", false)
    print "[NuvioAuth] saiu da conta"
    m.settingsOpen = false
    m.settings.visible = false
    m.nav.active = m.page
    m.area = "page"
    m.homeLoaded = false
    m.needsReload = true
    Auth_Open("onboarding")
end sub

sub Auth_StartQr()
    m.loginTimer.control = "stop"
    m.loginPoll = invalid
    m.authProfileTask = invalid
    m.login = { service: "nuvio", screen: true }
    m.auth.qr = ""
    m.auth.code = ""
    m.auth.status = L("Generando QR...")
    m.authTask = CreateObject("roSGNode", "AccountTask")
    m.authTask.mode = "nuvioQrStart"
    m.authTask.observeField("result", "onAuthStarted")
    m.authTask.control = "RUN"
end sub

sub onAuthStarted(event as object)
    task = event.getRoSGNode()
    if m.authTask = invalid or not task.isSameNode(m.authTask) then return
    m.authTask = invalid
    if not m.auth.visible or m.login = invalid then return
    r = task.result
    if not Bool_Of(r.ok, false)
        m.auth.status = "Não foi possível gerar o QR. Selecione Novo código para tentar novamente."
        m.auth.qr = ""
        return
    end if
    m.login.code = Str_Of(r.code)
    m.login.userCode = Str_Of(r.userCode)
    m.login.nonce = Str_Of(r.nonce)
    m.login.anon = Str_Of(r.anon)
    m.login.url = Str_Of(r.url)
    m.auth.qr = m.login.url
    m.auth.code = m.login.userCode
    m.auth.status = L("Esperando aprobación en tu teléfono...")
    interval = ToInt(r.interval, 3)
    if interval < 3 then interval = 3
    m.loginTimer.duration = interval
    m.loginTimer.control = "start"
end sub

sub onAuthEvent()
    ev = m.auth.event
    if ev = invalid then return
    kind = Str_Of(ev.type)
    if kind = "refresh"
        Auth_StartQr()
    else if kind = "exit"
        ' Sem conta nao ha para onde voltar: fecha o app.
        m.top.exitApp = true
    else if kind = "back"
        Auth_Close()
        focusCurrent()
    end if
end sub

sub Auth_Approved()
    ' QR approved is not yet "ready": wait for authenticated profiles.
    if m.authProfileTask <> invalid then return
    if St_Integrations().nuvioAccess = ""
        m.auth.status = "A autorização não gerou uma sessão válida. Selecione Novo código."
        m.loginTimer.control = "stop"
        return
    end if
    m.loginTimer.control = "stop"
    m.auth.status = "Conectado! Buscando seus perfis no Nuvio..."
    m.authProfileTask = CreateObject("roSGNode", "AccountTask")
    m.authProfileTask.mode = "nuvioProfiles"
    m.authProfileTask.observeField("result", "onAuthProfilesLoaded")
    m.authProfileTask.control = "RUN"
end sub

sub onAuthProfilesLoaded(event as object)
    task = event.getRoSGNode()
    if m.authProfileTask = invalid or not task.isSameNode(m.authProfileTask) then return
    m.authProfileTask = invalid
    if not m.auth.visible then return
    r = task.result
    if type(r) <> "roAssociativeArray" or not Bool_Of(r.ok, false)
        msg = "Não foi possível carregar os perfis. Escolha Novo QR para tentar novamente."
        if type(r) = "roAssociativeArray" and Str_Of(r.error) <> "" then msg = Str_Of(r.error)
        print "[NuvioAuth] perfil remoto indisponível, não exibindo perfil local"
        if m.login = invalid
            ' Only for a legacy session being restored, never keep a stale token.
            integ = St_Integrations()
            integ.nuvioAccess = ""
            integ.nuvioRefresh = ""
            St_SaveIntegrations(integ)
            Auth_StartQr()
            m.auth.status = "Sessão antiga indisponível. Autorize o novo QR para entrar."
        else
            m.auth.status = msg
        end if
        return
    end if
    print "[NuvioAuth] sessão confirmada; perfis remotos=" + ToInt(r.profiles, 0).ToStr()
    St_Set("authSeen", true)
    Auth_Close()
    if m.settingsOpen
        m.settingsOpen = false
        m.settings.visible = false
    end if
    refreshSettings()
    showProfiles()
    m.syncToast = true
    startQuietSync()
    Toast_Show("Conta conectada. Sincronizando conteúdos...")
end sub
