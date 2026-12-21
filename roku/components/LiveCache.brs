' Guarda a lista de canais dos addons, para a TV ao vivo abrir sem baixar tudo de novo.
' Nao grava o endereco do addon (pode ter senha): so o codigo dele, refeito na leitura.
function LC_Path() as string
    return "cachefs:/live_channels_" + Iptv_Pid() + ".json"
end function

function LC_Sig(addons as object) as string
    return "2:" + LA_Digest(addons.Join("|"))
end function

function LC_Read(addons as object) as dynamic
    raw = File_ReadOptional(LC_Path())
    if raw = "" then return invalid
    j = Json_Parse(raw)
    raw = invalid
    if type(j) <> "roAssociativeArray" or Str_Of(j.sig) <> LC_Sig(addons) or type(j.rows) <> "roArray" or j.rows.Count() = 0 then return invalid
    bases = {}
    for each base in addons
        bases[LA_Digest(base)] = base
    end for
    out = []
    for each r in j.rows
        if type(r) = "roArray" and r.Count() >= 8
            base = Str_Of(bases[r[7]])
            if base <> ""
                src = "addon:" + r[7]
                out.Push({ k: src + ":" + r[4] + ":" + r[5], n: r[0], l: r[1], g: r[2], e: r[3], t: "", s: src, u: "", addonBase: base, addonKind: r[4], addonId: r[5], addonName: r[6] })
            end if
        end if
    end for
    if out.Count() = 0 then return invalid
    age = CreateObject("roDateTime").AsSeconds() - ToInt(j.at, 0)
    if age < 0 then age = 999999
    return { channels: out, age: age }
end function

sub LC_Write(addons as object, channels as object, complete as boolean)
    if channels.Count() = 0 then return
    rows = []
    for each c in channels
        rows.Push([c.n, c.l, c.g, c.e, c.addonKind, c.addonId, c.addonName, Mid(c.s, 7)])
    end for
    at = 0
    ' Lista incompleta serve para abrir, mas e atualizada na proxima vez.
    if complete then at = CreateObject("roDateTime").AsSeconds()
    WriteAsciiFile(LC_Path(), FormatJson({ sig: LC_Sig(addons), at: at, rows: rows }))
end sub

' Junta M3U e addons, tira os adultos e separa por categoria.
function LC_Pack(r as object, own as object, live as object, flags as object) as object
    all = []
    all.Append(own)
    all.Append(live)
    total = all.Count()
    all = Adult_Filter(all)
    print "[Live] adult channels hidden="; total - all.Count(); " shown="; all.Count()
    out = { channels: Cat_Apply(all), errors: r.errors, epgs: r.epgs, liveDiag: r.liveDiag }
    out.Append(flags)
    return out
end function
