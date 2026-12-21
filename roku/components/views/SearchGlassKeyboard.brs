' Dedicated search keyboard. Existing text observer, search task and storage stay in MainScene.
sub init()
    m.query = m.top.findNode("query")
    m.host = m.top.findNode("keys")
    m.buttons = []
    m.keyIndex = 0
    ' Build 111: a single white pill under the focused key. Moving focus only
    ' touches the old and new key instead of repainting every key.
    m.focusPill = m.host.createChild("Poster")
    m.focusPill.uri = "pkg:/images/kb_focus.9.png"
    m.focusPill.height = 64
    m.focusPill.visible = false
    m.painted = -1
    alphabet = "abcdefghijklmnopqrstuvwxyz0123456789"
    for i = 0 to 35
        column = i mod 10
        lineIndex = Int(i / 10)
        addSearchKey(Mid(alphabet, i + 1, 1), column * 60, lineIndex * 76, 52, "")
    end for
    ' The final four columns of row 4 are a wide backspace key.
    addSearchKey("delete", 360, 228, 232, "pkg:/images/s/ic_backspace_32.png")
    ' Preserve clear and space actions below the alphanumeric keys.
    addSearchKey("clear", 0, 304, 172, "pkg:/images/s/ic_delete_32.png")
    addSearchKey("space", 180, 304, 412, "")
    m.top.observeField("focusedChild", "paintKeys")
    updateQuery()
    paintKeys()
end sub

sub addSearchKey(action as string, xpos as integer, ypos as integer, keyWidth as integer, iconUri as string)
    tile = m.host.createChild("Group")
    tile.translation = [xpos, ypos]
    bg = tile.createChild("Poster")
    bg.width = keyWidth
    bg.height = 64
    bg.uri = "pkg:/images/det_action_graphite.9.png"
    lb = invalid
    icon = invalid
    if iconUri <> ""
        icon = tile.createChild("Poster")
        icon.uri = iconUri
        icon.width = 32
        icon.height = 32
        icon.translation = [Int((keyWidth - 32) / 2), 16]
    else
        lb = tile.createChild("Label")
        lb.width = keyWidth
        lb.height = 64
        lb.horizAlign = "center"
        lb.vertAlign = "center"
        lb.font = NV_InterFont("Regular", 32)
        lb.text = action
        if action = "space" then lb.text = L("Espacio")
    end if
    m.buttons.Push({ action: action, bg: bg, label: lb, icon: icon, x: xpos, y: ypos, w: keyWidth, center: xpos + keyWidth / 2, row: Int(ypos / 76) })
end sub

sub updateQuery()
    if m.query = invalid then return
    value = m.top.text
    if value = ""
        m.query.text = L("Buscar películas y series")
        m.query.color = "0xBDBDBDFF"
    else
        if Len(value) > 26 then value = "…" + Right(value, 25)
        m.query.text = value
        m.query.color = "0xFFFFFFFF"
    end if
end sub

sub paintKeys()
    if m.buttons = invalid or m.buttons.Count() = 0 then return
    target = -1
    if m.top.isInFocusChain() then target = m.keyIndex
    if target = m.painted then return
    if m.painted >= 0 and m.painted < m.buttons.Count() then setKeyLook(m.buttons[m.painted], false)
    if target >= 0
        item = m.buttons[target]
        setKeyLook(item, true)
        m.focusPill.translation = [item.x, item.y]
        m.focusPill.width = item.w
        m.focusPill.visible = true
    else
        m.focusPill.visible = false
    end if
    m.painted = target
end sub

sub setKeyLook(item as object, active as boolean)
    ink = "0xFFFFFFFF"
    if active then ink = "0x0B0C0EFF"
    item.bg.visible = not active
    if item.label <> invalid then item.label.color = ink
    if item.icon <> invalid then item.icon.blendColor = ink
end sub

function moveVertical(stepDir as integer) as boolean
    current = m.buttons[m.keyIndex]
    targetRow = current.row + stepDir
    closest = -1
    distance = 10000.0
    for i = 0 to m.buttons.Count() - 1
        item = m.buttons[i]
        if item.row = targetRow
            diff = Abs(item.center - current.center)
            if diff < distance
                distance = diff
                closest = i
            end if
        end if
    end for
    if closest < 0 then return false
    m.keyIndex = closest
    paintKeys()
    return true
end function

sub enterSearchKey(action as string)
    value = m.top.text
    if action = "delete"
        if Len(value) > 0 then m.top.text = Left(value, Len(value) - 1)
    else if action = "clear"
        m.top.text = ""
    else if action = "space"
        m.top.text = value + " "
    else
        m.top.text = value + action
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if m.global.hasField("activity") then m.global.activity = true
    current = m.buttons[m.keyIndex]
    if key = "OK"
        enterSearchKey(current.action)
        return true
    else if key = "left" or key = "right"
        nextIndex = m.keyIndex + 1
        if key = "left" then nextIndex = m.keyIndex - 1
        if nextIndex < 0 or nextIndex >= m.buttons.Count() then return false
        if m.buttons[nextIndex].row <> current.row then return false
        m.keyIndex = nextIndex
        paintKeys()
        return true
    else if key = "up"
        return moveVertical(-1)
    else if key = "down"
        return moveVertical(1)
    else if key = "replay" or key = "rewind" or key = "backspace"
        enterSearchKey("delete")
        return true
    else if Left(key, 4) = "Lit_" and Len(key) > 4
        ' Roku mobile/ECP sends literal text events to the focused node.
        literal = Mid(key, 5)
        m.top.text = m.top.text + literal
        return true
    end if
    return false
end function
