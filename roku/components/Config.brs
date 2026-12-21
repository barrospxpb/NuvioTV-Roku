function Config_NuvioServer() as string
    return "https://api.nuvio.tv"
end function

function Config_NuvioWeb() as string
    return "https://nuvio.tv"
end function

' O empacotar.ps1 poe a chave em data/tmdb.txt so dentro do ZIP; ela nunca fica na pasta do codigo.
function Config_TmdbKey() as string
    if m.configTmdb = invalid then m.configTmdb = ReadAsciiFile("pkg:/data/tmdb.txt").Trim()
    return m.configTmdb
end function

function Config_TraktClientId() as string
    return ""
end function

function Config_TraktClientSecret() as string
    return ""
end function

function Config_SimklClientId() as string
    return ""
end function

function Config_MdbClientId() as string
    return ""
end function
