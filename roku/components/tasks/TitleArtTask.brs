sub init()
    m.top.functionName = "execute"
end sub

sub execute()
    lang = m.top.language
    kind = m.top.kind
    id = m.top.metaId
    result = { title: "", logo: "", textOnly: false, verifiedLanguage: false }
    if not CreateObject("roRegex", "^(tt[0-9]+|tmdb:[0-9]+)$", "").IsMatch(id) or not CreateObject("roRegex", "^[A-Za-z0-9-]{1,11}$", "").IsMatch(lang)
        m.top.result = result
        return
    end if
    ' Same language-specific catalog as Legacy; no credentials in this request.
    url = "https://catalog.nuvio.tv/%7B%22language%22%3A%22" + lang + "%22%7D/meta/" + kind + "/" + id + ".json"
    response = Http_FetchJson(url, 5000)
    if type(response) = "roAssociativeArray" and type(response.meta) = "roAssociativeArray"
        result.title = Str_Of(response.meta.name)
        result.logo = TitleArt_Usable(Str_Of(response.meta.logo))
    end if
    if m.top.scope = "home" and LCase(Left(lang, 2)) = "pt"
        ' One catalog request normally suffices; do not repeat TMDB queries
        ' for a logo we will not replace during this focus session.
        if Instr(1, LCase(result.logo), "images.metahub.space/logo/") > 0 then result.logo = ""
        if result.logo <> ""
            m.top.result = result
            return
        end if
    end if
    ' The optional TMDB key can verify the actual image language. No English
    ' fallback when the returned image is known foreign and the title differs.
    integ = St_Integrations()
    key = Key_Tmdb(integ)
    if integ.tmdbEnabled and integ.tmdbArtwork and key <> ""
        result = TitleArt_Tmdb(result, id, kind, lang, key)
    end if
    m.top.result = result
end sub

function TitleArt_Usable(url as string) as string
    if url = "" then return ""
    if LCase(Left(url, 8)) <> "https://" and LCase(Left(url, 7)) <> "http://" then return ""
    clean = LCase(url.Split("?")[0])
    if Right(clean, 4) = ".svg" then return ""
    return url
end function

function TitleArt_Tmdb(result as object, id as string, kind as string, lang as string, key as string) as object
    media = "movie"
    if kind = "series" then media = "tv"
    num = ""
    if Left(id, 5) = "tmdb:"
        num = Mid(id, 6)
    else
        found = Http_FetchJson("https://api.themoviedb.org/3/find/" + id + "?external_source=imdb_id&api_key=" + key, 5000)
        if type(found) = "roAssociativeArray"
            items = found.movie_results
            if media = "tv" then items = found.tv_results
            if type(items) = "roArray" and items.Count() > 0 then num = Str_Any(items[0].id)
        end if
    end if
    if num = "" then return result
    base = LCase(Left(lang, 2))
    url = "https://api.themoviedb.org/3/" + media + "/" + num + "?api_key=" + key + "&language=" + lang + "&append_to_response=images&include_image_language=" + base + ",en,null"
    d = Http_FetchJson(url, 6000)
    if type(d) <> "roAssociativeArray" then return result
    title = Str_Of(d.title)
    original = Str_Of(d.original_title)
    if media = "tv"
        title = Str_Of(d.name)
        original = Str_Of(d.original_name)
    end if
    if title <> "" then result.title = title
    if type(d.images) <> "roAssociativeArray" or type(d.images.logos) <> "roArray" then return result
    local = ""
    sameTitle = ""
    foreignCatalog = false
    for each entry in d.images.logos
        if type(entry) = "roAssociativeArray"
            path = Str_Of(entry.file_path)
            code = LCase(Str_Of(entry.iso_639_1))
            if Left(path, 1) = "/" and Right(LCase(path), 4) <> ".svg"
                if code = base and local = "" then local = path
                if code = "en" and title <> "" and LCase(title) = LCase(original) and sameTitle = "" then sameTitle = path
                if code <> "" and code <> base and Instr(1, result.logo, "image.tmdb.org/t/p/") > 0
                    if Right(result.logo, Len(path)) = path then foreignCatalog = true
                end if
            end if
        end if
    end for
    if local <> ""
        result.logo = "https://image.tmdb.org/t/p/w500" + local
        result.verifiedLanguage = true
    else if sameTitle <> ""
        result.logo = "https://image.tmdb.org/t/p/w500" + sameTitle
        result.verifiedLanguage = true
    else if foreignCatalog or result.logo = ""
        if result.title <> ""
            result.logo = ""
            result.textOnly = true
        end if
    end if
    return result
end function
