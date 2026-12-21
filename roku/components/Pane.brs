' Informacoes do titulo em foco para as telas com InfoPane (colecao, Ver tudo e Descobrir).
function Pane_Rows() as dynamic
    if m.page = "folder" and Bool_Of(m.folderPaged, false) and not Bool_Of(m.folderLeaving, false) then return m.libraryRows
    if m.page = "discover" then return m.discoverRows
    return invalid
end function

function Pane_Item() as dynamic
    rows = Pane_Rows()
    if rows = invalid then return invalid
    item = getRowItem(rows, rows.rowItemFocused)
    ' Com o foco na barra, mostra o primeiro titulo da grade.
    if item = invalid then item = getRowItem(rows, [0, 0])
    return item
end function

sub Pane_Paint()
    item = Pane_Item()
    if item = invalid then return
    pane = m.folderPane
    if m.page = "discover" then pane = m.discoverPane
    d = heroData(item, m.metaCache[item.metaId])
    if m.folderArtId <> item.metaId
        Pane_Stop()
        m.folderArtId = item.metaId
        if item.metaId <> "" and m.metaCache[item.metaId] = invalid then m.folderArtTimer.control = "start"
    end if
    pane.data = {
        title: d.title
        logo: Logo_Local(Str_Of(d.logo))
        rating: d.rating
        metaLine: Disc_LineGenres(Str_Of(d.metaLine))
        description: d.description
        background: Img_Sized(Str_Of(d.background), "w780")
        backgroundFallback: Img_Sized(Str_Of(d.backgroundFallback), "w780")
    }
end sub

' Busca so os detalhes do titulo em foco; nunca mexe nos dados do perfil.
sub Pane_Stop()
    if m.folderArtTimer <> invalid then m.folderArtTimer.control = "stop"
    old = m.folderArtTask
    m.folderArtTask = invalid
    m.folderArtId = ""
    if old <> invalid
        old.unobserveField("meta")
        old.control = "STOP"
    end if
end sub

sub onFolderArtTimer()
    rows = Pane_Rows()
    if rows = invalid or m.area <> "page" or overlayOpen() then return
    item = Pane_Item()
    if item = invalid or item.metaId <> m.folderArtId or item.metaId = "" then return
    if m.metaCache[item.metaId] <> invalid or m.folderArtTask <> invalid then return
    task = CreateObject("roSGNode", "MetaTask")
    task.manifests = m.manifests
    task.kind = item.itemType
    task.metaId = item.metaId
    task.observeField("meta", "onFolderArtMeta")
    m.folderArtTask = task
    task.control = "RUN"
end sub

sub onFolderArtMeta(event as object)
    task = event.getRoSGNode()
    if m.folderArtTask = invalid or not task.isSameNode(m.folderArtTask) then return
    m.folderArtTask = invalid
    if task.meta <> invalid then cacheMeta(task.metaId, task.meta)
    if task.metaId = m.folderArtId then Pane_Paint()
end sub

' UCase so entende letras sem acento.
function Str_Upper(text as string) as string
    out = UCase(text)
    for each p in [["á", "Á"], ["à", "À"], ["â", "Â"], ["ã", "Ã"], ["é", "É"], ["ê", "Ê"], ["í", "Í"], ["ó", "Ó"], ["ô", "Ô"], ["õ", "Õ"], ["ú", "Ú"], ["ü", "Ü"], ["ç", "Ç"], ["ñ", "Ñ"]]
        out = out.Replace(p[0], p[1])
    end for
    return out
end function

' Destaque de uma pasta sem fundo proprio: a capa ampliada e desfocada, com o nome da pasta.
' Volta invalid quando a pasta tem fundo escolhido no Nuvio.
function Folder_Hero(item as object) as dynamic
    if not item.hasField("folder") or type(item.folder) <> "roAssociativeArray" then return invalid
    if Str_Of(item.folder.backdrop) <> "" then return invalid
    col = ""
    if item.hasField("colTitle") then col = Str_Of(item.colTitle).Replace(Chr(164), "").Trim()
    line = col
    row = item.getParent()
    if row <> invalid
        n = row.getChildCount()
        count = n.ToStr() + L(" carpetas")
        if n = 1 then count = L("1 carpeta")
        if line <> "" then line = line + " · "
        line = line + count
    end if
    kicker = L("Colección")
    if col <> "" then kicker = kicker + " · " + col
    logo = ""
    if item.hasField("logo") then logo = Str_Of(item.logo)
    return { title: item.title, logo: logo, background: item.background, rating: "", metaLine: line, description: "", soft: true, kicker: Str_Upper(kicker) }
end function
