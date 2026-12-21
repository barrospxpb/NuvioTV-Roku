sub init()
    m.qrImage = m.top.findNode("qrImage")
    m.qrSpin = m.top.findNode("qrSpin")
    m.codeText = m.top.findNode("codeText")
    m.site = m.top.findNode("site")
    m.statusText = m.top.findNode("statusText")
    m.buttonsGroup = m.top.findNode("buttons")
    m.qrSpin.poster.uri = "pkg:/images/spinner.png"
    m.qrSpin.poster.width = 96
    m.qrSpin.poster.height = 96
    m.qrSpin.poster.blendColor = "0x0D0D0DFF"
    m.index = 0
    m.buttons = []
    m.qrImage.observeField("loadStatus", "onQrStatus")
    render()
end sub

sub render()
    m.top.findNode("title").text = "Bem-vindo ao Nuvio"
    m.top.findNode("lead").text = "Aponte a câmera do celular para o código" + Chr(10) + "e entre com sua conta."
    m.top.findNode("terms").text = "Ao entrar, você concorda com os Termos do Nuvio."
    defs = [{ id: "refresh", label: "Novo código" }]
    if m.top.mode <> "onboarding" then defs.Push({ id: "back", label: "Voltar" })
    buildButtons(defs)
end sub

sub buildButtons(defs as object)
    m.buttonsGroup.removeChildrenIndex(m.buttonsGroup.getChildCount(), 0)
    m.buttons = []
    w = 252
    gap = 18
    x = Int((735 - defs.Count() * w - (defs.Count() - 1) * gap) / 6) * 3
    for i = 0 to defs.Count() - 1
        g = m.buttonsGroup.createChild("Group")
        g.translation = [x, 0]
        bg = g.createChild("Poster")
        bg.width = w
        bg.height = 72
        label = g.createChild("Label")
        label.font = NV_InterFont("Bold", 30)
        label.width = w
        label.height = 72
        label.horizAlign = "center"
        label.vertAlign = "center"
        label.text = defs[i].label
        m.buttons.Push({ id: defs[i].id, bg: bg, label: label })
        x = x + w + gap
    end for
    if m.index >= m.buttons.Count() then m.index = 0
    paint()
end sub

sub paint()
    for i = 0 to m.buttons.Count() - 1
        b = m.buttons[i]
        if i = m.index
            b.bg.uri = "pkg:/images/login_btn_on.png"
            b.label.color = "0x0B0C0EFF"
        else
            b.bg.uri = "pkg:/images/login_btn_off.png"
            b.label.color = "0xFFFFFFFF"
        end if
    end for
end sub

sub onQr()
    url = m.top.qr
    m.site.visible = false
    if url = ""
        m.qrImage.uri = ""
        m.qrSpin.visible = true
        m.qrSpin.control = "start"
        return
    end if
    if Instr(1, url, "nuvio.tv") > 0 then m.site.visible = true
    m.qrImage.uri = "https://api.qrserver.com/v1/create-qr-code/?size=420x420&margin=0&data=" + url.EncodeUriComponent()
end sub

sub onQrStatus()
    if m.qrImage.loadStatus = "ready" or m.qrImage.loadStatus = "failed"
        m.qrSpin.visible = false
        m.qrSpin.control = "stop"
    end if
end sub

sub onCode()
    m.codeText.text = m.top.code
end sub

sub onStatus()
    m.statusText.text = m.top.status
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return true
    if key = "left" and m.index > 0
        m.index = m.index - 1
        paint()
    else if key = "right" and m.index < m.buttons.Count() - 1
        m.index = m.index + 1
        paint()
    else if key = "OK" and m.index < m.buttons.Count()
        m.top.event = { type: m.buttons[m.index].id }
    else if key = "back"
        if m.top.mode = "onboarding" then m.top.event = { type: "exit" } else m.top.event = { type: "back" }
    end if
    return true
end function
