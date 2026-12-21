' Junta as categorias repetidas dos addons em poucas, sempre na mesma ordem.
' Os .{1,4} aceitam letra com acento, sem acento ou com o acento quebrado pelo addon.
function Cat_Order() as object
    return ["Globo", "SBT", "Record", "Band", "Canais abertos", "Jogos do dia", "Esportes", "A Fazenda", "Realities", "Filmes e séries", "Streamings", "Novelas e doramas", "Desenhos e animes", "Infantil", "Notícias", "Documentários", "Variedades", "Música", "Rádios", "Religiosos", "24 horas", "Outros"]
end function

' Regras para o nome da categoria. "?" = a categoria mistura tudo, entao decide pelo nome do canal.
function Cat_GroupRules() as object
    return [
        ["A Fazenda", "fazenda"]
        ["Realities", "reality|realities|bbb|big brother"]
        ["Jogos do dia", "jogos d|jogos de hoje|agenda"]
        ["Esportes", "esport|sport|espn|premiere|futebol|nba|nfl|ufc|lutas|combate|caz.{1,2} ?tv|dazn|danz|goat|(^|[^a-z])ge ?tv"]
        ["Notícias", "not.{1,4}cia|jornal|news"]
        ["Rádios", "r.{1,4}dio"]
        ["Religiosos", "religios|cat.{1,4}lic|esp.{1,4}rita|evang.{1,4}lic|gospel"]
        ["Desenhos e animes", "desenho|anime|to+kusatsu|south park|cartoon"]
        ["Infantil", "infant|nickelodeon|kids"]
        ["Novelas e doramas", "novela|dorama"]
        ["Streamings", "disney|paramount|prime|apple ?tv|(^|[^a-z])max([^a-z]|$)|netflix|globoplay"]
        ["Documentários", "document|discovery|curiosidade|natureza|investiga|sobrenatural"]
        ["Música", "m.{1,4}sica|mtv|music"]
        ["Filmes e séries", "filme|(^|[^a-z])s.{1,4}ries?([^a-z]|$)|cine|hbo|telecine|com.{1,4}dia|drama|runtime|retr|movie|jornada nas estrelas|star trek"]
        ["Variedades", "variedade|entretenimento|estilo de vida|programas de tv|agro"]
        ["Globo", "globo"]
        ["SBT", "sbt"]
        ["Record", "record"]
        ["Band", "(^|[^a-z])band([^a-z]|$)"]
        ["?Canais abertos", "aberto|p.{1,4}blico|tv brasileira"]
        ["?Esportes", "pay.?per.?view|ppv|pvv"]
        ["?24 horas", "24 ?h"]
    ]
end function

' Regras para o nome do canal, usadas so nas categorias misturadas (4K, H265, 24H, Abertos...).
function Cat_ChannelRules() as object
    return [
        ["A Fazenda", "fazenda"]
        ["Realities", "bbb|big brother|reality"]
        ["Notícias", "news|cnn|not.{1,4}cias|jornal"]
        ["Esportes", "sport|espn|premiere|combate|ufc|caz.{1,2} ?tv|dazn|goat|(^|[^a-z])ge ?tv|(^|[^a-z])nba([^a-z]|$)|futebol"]
        ["Infantil", "nick|cartoon|gloob|kids|boomerang|tooncast|disney (jr|junior|channel)|baby"]
        ["Novelas e doramas", "novela|dorama|(^|[^a-z])viva([^a-z]|$)"]
        ["Desenhos e animes", "desenho|anime|crunchyroll"]
        ["Variedades", "gnt|multishow|tlc|food|health|discovery (h|home)|(^|[^a-z])off([^a-z]|$)"]
        ["Documentários", "discovery|history|animal planet|nat.? ?geo|national geo|document|curta"]
        ["Música", "mtv|(^|[^a-z])bis([^a-z]|$)|music|m.{1,4}sica"]
        ["Rádios", "r.{1,4}dio|(^|[^a-z])fm([^a-z]|$)"]
        ["Religiosos", "can.{1,4}o nova|aparecida|gospel|rede vida|igreja"]
        ["Filmes e séries", "hbo|telecine|megapix|universal|warner|tnt|sony|(^|[^a-z])(axn|amc|tcm|fx|space|star|syfy|usa|cine[a-z]*|max)([^a-z]|$)|paramount|a&e|lifetime|comedy|filme"]
        ["Globo", "globo|(^|[^a-z])(rpc|rbs|eptv|nsc|inter ?tv)([^a-z]|$)"]
        ["SBT", "(^|[^a-z])sbt([^a-z]|$)"]
        ["Record", "(^|[^a-z])record"]
        ["Band", "(^|[^a-z])band([^a-z]|$)|bandeirantes"]
        ["Canais abertos", "tv brasil|cultura|rede ?tv|gazeta|futura|senado|c.{1,4}mara"]
    ]
end function

function Cat_Compile(rules as object) as object
    out = []
    for each r in rules
        out.Push({ name: r[0], re: CreateObject("roRegex", r[1], "i") })
    end for
    return out
end function

function Cat_Match(rules as object, text as string) as string
    for each r in rules
        if r.re.IsMatch(text) then return r.name
    end for
    return ""
end function

' Tira o " · nome do addon" do fim, para o nome do addon nao confundir as regras.
function Cat_Base(group as string) as string
    parts = group.Split(" · ")
    if parts.Count() < 2 then return group
    parts.Pop()
    return parts.Join(" ")
end function

function Cat_Apply(channels as object) as object
    groupRules = Cat_Compile(Cat_GroupRules())
    channelRules = Cat_Compile(Cat_ChannelRules())
    order = Cat_Order()
    groups = {}
    buckets = {}
    buckets.SetModeCaseSensitive()
    for each name in order
        buckets[name] = []
    end for
    unknown = []
    for each c in channels
        g = Str_Of(c.g)
        if not groups.DoesExist(g)
            ' Canal que ja passou por aqui (lista guardada) mantem a categoria.
            if buckets.DoesExist(g) then groups[g] = g else groups[g] = Cat_Match(groupRules, Cat_Base(g))
        end if
        cat = groups[g]
        if cat = "" or Left(cat, 1) = "?"
            fallback = Mid(cat, 2)
            if fallback = "" then fallback = "Outros"
            cat = Cat_Match(channelRules, Str_Of(c.n))
            if cat = "" then cat = fallback
            if cat = "Outros" then unknown.Push(Cat_Base(g) + " > " + Str_Of(c.n))
        end if
        c.g = cat
        buckets[cat].Push(c)
    end for
    out = []
    for each name in order
        list = buckets[name]
        ' Jogos do dia fica na ordem do addon, que costuma ser a do horario.
        if name <> "Jogos do dia" then list.SortBy("n", "i")
        if list.Count() > 0 then print "[Live] category "; name; "="; list.Count()
        out.Append(list)
    end for
    ' Nomes que nenhuma regra reconheceu, para ajustar as regras pelo log.
    for i = 0 to unknown.Count() - 1
        if i >= 80 then exit for
        print "[Live] Outros: "; unknown[i]
    end for
    return out
end function
