# Genera DOCX Open XML sin automatizar el guardado de Microsoft Word.
# Ejecutar: powershell -NoProfile -ExecutionPolicy Bypass -File tools/New-InitialPlanning.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$projectRoot = Split-Path $PSScriptRoot -Parent
$content = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'initial_planning_content.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$outputPath = Join-Path $projectRoot 'docs/SideQuest_Tarea1_Planificacion_Inicial.docx'
$imagePath = Join-Path $projectRoot 'docs/evidencias/android_after_tap.png'
if (-not (Test-Path -LiteralPath $imagePath)) { throw 'Falta captura real Android.' }
$utf8 = [Text.UTF8Encoding]::new($false)

function Escape-Xml([string]$value) { [Security.SecurityElement]::Escape($value) }
function New-Run([string]$value, [bool]$bold = $false, [int]$size = 22) {
    $weight = if ($bold) {'<w:b/>'} else {''}
    '<w:r><w:rPr>' + $weight + '<w:color w:val="000000"/><w:sz w:val="' + $size + '"/></w:rPr><w:t xml:space="preserve">' + (Escape-Xml $value) + '</w:t></w:r>'
}
$body = [Text.StringBuilder]::new()
foreach ($paragraph in $content) {
    if ($paragraph.pageBreak) {
        [void]$body.Append('<w:p><w:r><w:br w:type="page"/></w:r></w:p>')
    } elseif ($paragraph.image) {
        # PNG real 1080x2400; altura 300 puntos y ancho proporcional 135 puntos.
        [void]$body.Append(@'
<w:p><w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="1714500" cy="3810000"/><wp:docPr id="1" name="Ejecucion Android" descr="Captura real SideQuest inicial, contador 1"/><wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic><pic:nvPicPr><pic:cNvPr id="1" name="android_after_tap.png"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed="rIdImage"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="1714500" cy="3810000"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>
'@)
    } else {
        [void]$body.Append('<w:p><w:pPr><w:pStyle w:val="Normal"/><w:spacing w:after="120"/></w:pPr>')
        if ($paragraph.title) {
            [void]$body.Append((New-Run $paragraph.title $true 32))
        } else {
            [void]$body.Append((New-Run $paragraph.label $true))
            [void]$body.Append((New-Run $paragraph.body))
        }
        [void]$body.Append('</w:p>')
    }
}
$documentXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><w:body>' + $body.ToString() + '<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1000" w:right="1080" w:bottom="1000" w:left="1080" w:header="0" w:footer="0"/></w:sectPr></w:body></w:document>'
$entries = @{
    '[Content_Types].xml' = '<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/></Types>'
    '_rels/.rels' = '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rIdDocument" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'
    'word/document.xml' = $documentXml
    'word/_rels/document.xml.rels' = '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/><Relationship Id="rIdImage" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/android_after_tap.png"/></Relationships>'
    'word/styles.xml' = '<?xml version="1.0" encoding="UTF-8"?><w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/><w:color w:val="000000"/><w:sz w:val="22"/><w:lang w:val="es-BO"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="120" w:line="240" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults><w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style></w:styles>'
}
$stream = [IO.File]::Open($outputPath, [IO.FileMode]::Create)
$archive = [IO.Compression.ZipArchive]::new($stream, [IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($entryName in $entries.Keys) {
        # Verificar XML antes de empaquetarlo.
        $null = [xml]$entries[$entryName]
        $entry = $archive.CreateEntry($entryName)
        $writer = [IO.StreamWriter]::new($entry.Open(), $utf8)
        $writer.Write($entries[$entryName])
        $writer.Dispose()
    }
    $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $imagePath, 'word/media/android_after_tap.png')
} finally {
    $archive.Dispose()
    $stream.Dispose()
}
$check = [IO.Compression.ZipFile]::OpenRead($outputPath)
try {
    $reader = [IO.StreamReader]::new($check.GetEntry('word/document.xml').Open())
    $savedXml = [xml]$reader.ReadToEnd()
    $reader.Dispose()
    if (-not $savedXml.DocumentElement.InnerText.Contains('Definición del MVP')) { throw 'Falta contenido obligatorio.' }
    Write-Output "DOCX Open XML generado y validado. Entradas: $($check.Entries.Count)."
    Write-Output $outputPath
} finally { $check.Dispose() }
