sub init()
    m.top.functionName = "execute"
end sub

function Disc_HasMetas(data as dynamic) as boolean
    if type(data) <> "roAssociativeArray" then return false
    if type(data.metas) <> "roArray" then return false
    return data.metas.Count() > 0
end function

sub execute()
    kind = m.top.kind
    extras = []
    name = m.top.filter
    if name = "" then name = "genre"
    if m.top.genre <> "" then extras.Push(name + "=" + m.top.genre.EncodeUriComponent())
    if m.top.skip > 0 then extras.Push("skip=" + m.top.skip.ToStr())
    path = "/" + m.top.catalogId.EncodeUriComponent()
    if extras.Count() > 0 then path = path + "/" + extras.Join("&")
    res = Http_Fetch([Addon_Url(m.top.base, "/catalog/" + kind.EncodeUriComponent() + path + ".json")], 20000, 0)
    data = res.data[0]
    ' Catalogo com tipo personalizado ("Filmes"): se vier vazio, pede com o tipo de verdade.
    if m.top.altKind <> "" and m.top.altKind <> kind and m.top.skip = 0 and not Disc_HasMetas(data)
        again = Http_Fetch([Addon_Url(m.top.base, "/catalog/" + m.top.altKind.EncodeUriComponent() + path + ".json")], 20000, 0)
        if Disc_HasMetas(again.data[0])
            res = again
            data = again.data[0]
            kind = m.top.altKind
        end if
    end if
    if type(data) <> "roAssociativeArray" or type(data.metas) <> "roArray"
        m.top.result = { items: [], count: 0, error: res.diag[0] }
        return
    end if
    pattern = Poster_Pattern("search")
    items = []
    foreign = []
    for each meta in data.metas
        if type(meta) = "roAssociativeArray" and IsStr(meta.id)
            ' Titulo com tipo personalizado abre como filme ou serie de verdade.
            own = LCase(Str_Of(meta["type"]))
            if m.top.altKind <> "" and own <> "movie" and own <> "series" then meta["type"] = m.top.altKind
            it = Catalog_ItemData(meta, kind, pattern)
            if Str_HasForeign(it.title)
                foreign.Push({ id: Str_Of(it.metaId), kind: Str_Of(it.kind), title: it.title, original: it.title, ref: it })
            else
                it.title = Str_Glyphs(it.title)
            end if
            items.Push(it)
        end if
    end for
    if foreign.Count() > 0
        Names_Translate(foreign)
        for each f in foreign
            f.ref.title = f.title
        end for
    end if
    m.top.result = { items: items, count: data.metas.Count(), error: "", kind: kind }
end sub
