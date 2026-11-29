sub init()
    m.top.functionName = "execute"
end sub

sub execute()
    out = { ok: false, lines: [] }
    id = m.top.imdb
    rx = CreateObject("roRegex", "^tt[0-9]+$", "")
    if rx.IsMatch(id)
        q = Chr(34)
        lang = "en"
        if m.global <> invalid and m.global.hasField("uiLang") then lang = LCase(Left(Str_Of(m.global.uiLang), 2))
        langRx = CreateObject("roRegex", "^[a-z]{2}$", "")
        if not langRx.IsMatch(lang) then lang = "en"
        ' IMDb P345 is the same identity anchor used by Legacy (seriefrases.c).
        query = "PREFIX wdt: <http://www.wikidata.org/prop/direct/> PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#> SELECT (SAMPLE(?n) AS ?episodes) (SAMPLE(?dur) AS ?duration) (SAMPLE(?networkLabel) AS ?network) (SAMPLE(?basedLabel) AS ?based) WHERE { ?item wdt:P345 " + q + id + q + " . OPTIONAL { ?item wdt:P1113 ?n } OPTIONAL { ?item wdt:P2047 ?dur } OPTIONAL { ?item wdt:P449 ?net . ?net rdfs:label ?networkLabel FILTER(LANG(?networkLabel) = " + q + lang + q + ") } OPTIONAL { ?item wdt:P144 ?base . ?base rdfs:label ?basedLabel FILTER(LANG(?basedLabel) = " + q + lang + q + ") } }"
        url = "https://query.wikidata.org/sparql?format=json&query=" + query.EncodeUriComponent()
        resp = Http_Request("GET", url, { "User-Agent": "NuvioTV-Roku/1.0 (https://github.com/barrospxpb/NuvioTV-Roku)", "Accept": "application/sparql-results+json" }, invalid, 8000)
        data = resp.json
        if resp.code = 200 and type(data) = "roAssociativeArray" and type(data.results) = "roAssociativeArray" and type(data.results.bindings) = "roArray"
            out.ok = true
            if data.results.bindings.Count() > 0
                row = data.results.bindings[0]
                for each field in [{ id: "episodes", label: L("Episodios") }, { id: "network", label: L("Cadena") }, { id: "based", label: L("Basado en") }]
                    if type(row[field.id]) = "roAssociativeArray"
                        value = Str_Of(row[field.id].value)
                        if value <> "" then out.lines.Push(field.label + ": " + value)
                    end if
                end for
            end if
        end if
    end if
    m.top.result = out
end sub
