' Create an independent font node: callers may override size without affecting other labels.
' Faces match Nuvio Native Legacy; size is specified in the app's FHD coordinates.
function NV_InterFont(weight as string, pixelSize as integer) as object
    f = CreateObject("roSGNode", "Font")
    f.uri = "pkg:/fonts/InterDisplay-" + weight + ".ttf"
    f.size = pixelSize
    return f
end function
