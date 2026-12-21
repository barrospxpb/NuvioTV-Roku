' Canais adultos nunca aparecem na TV ao vivo (pedido do dono, sem opcao nas Configuracoes).
' Reconhece pelo nome da categoria, do catalogo ou do canal.
function Adult_Rules() as object
    return {
        strong: CreateObject("roRegex", "(^|[^a-z0-9])(only[ ._-]*fans|privacy|xxx+|porn[a-z]*|erotic[a-z]*|er\xc3[\xb3\x93]tic[a-z]*|hentai|nsfw|sexy? *hot|sextreme|playboy|brasileirinhas|buttman|18 *\+|\+ *18)([^a-z0-9]|$)", "i")
        word: CreateObject("roRegex", "(^|[^a-z0-9])(adultos?|adults?)([^a-z0-9]|$)", "i")
        safe: CreateObject("roRegex", "swim|swin|anima|anime|desenho|cartoon|hits|contempor", "i")
    }
end function

function Adult_Is(rules as object, text as string) as boolean
    if text = "" then return false
    if rules.strong.IsMatch(text) then return true
    return rules.word.IsMatch(text) and not rules.safe.IsMatch(text)
end function

function Adult_Filter(channels as object) as object
    rules = Adult_Rules()
    groups = {}
    out = []
    for each c in channels
        g = Str_Of(c.g)
        if not groups.DoesExist(g) then groups[g] = Adult_Is(rules, g)
        if not groups[g] and not Adult_Is(rules, Str_Of(c.n)) then out.Push(c)
    end for
    return out
end function
