# Render 04_sequence.puml, align thin X in SVG, rasterize SVG->PNG via Edge.
$ErrorActionPreference = 'Stop'
[System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::InvariantCulture
Set-Location $PSScriptRoot

java -jar plantuml.jar -tpng -tsvg 04_sequence.puml | Out-Null

$svg = Get-Content Medora_Sequence.svg -Raw -Encoding UTF8
$svgW = [double]([regex]::Match($svg, 'width="(\d+(?:\.\d+)?)px"').Groups[1].Value)
$svgH = [double]([regex]::Match($svg, 'height="(\d+(?:\.\d+)?)px"').Groups[1].Value)

$lineRe = [regex]'<line style="stroke:#000000;stroke-width:2;" x1="([^"]+)" x2="([^"]+)" y1="([^"]+)" y2="([^"]+)"/>'
$xs = @()
foreach ($m in $lineRe.Matches($svg)) {
  $x1 = [double]$m.Groups[1].Value; $x2 = [double]$m.Groups[2].Value
  $y1 = [double]$m.Groups[3].Value; $y2 = [double]$m.Groups[4].Value
  $dx = [Math]::Abs($x2 - $x1); $dy = [Math]::Abs($y2 - $y1)
  if ($dx -gt 10 -and $dx -lt 30 -and $dy -gt 10 -and $dy -lt 30) {
    $xs += [pscustomobject]@{ Y1 = $y1; Y2 = $y2; Cx = (($x1 + $x2) / 2.0); Raw = $m.Value }
  }
}

$marks = @()
foreach ($g in ($xs | Group-Object { [math]::Round($_.Cx, 0) })) {
  $cx = ($g.Group | ForEach-Object { $_.Cx } | Measure-Object -Average).Average
  $allY = @(); foreach ($L in $g.Group) { $allY += $L.Y1; $allY += $L.Y2 }
  $yMin = ($allY | Measure-Object -Minimum).Minimum
  $yMax = ($allY | Measure-Object -Maximum).Maximum
  $marks += [pscustomobject]@{ Cx = $cx; YMin = $yMin; YMax = $yMax }
}
$marks = @($marks | Sort-Object Cx)
if ($marks.Count -lt 2) { throw "Destroy marks not found in SVG" }

$half = 5.5
$stroke = 0.8
$targetYMin = ($marks | ForEach-Object { $_.YMin } | Measure-Object -Maximum).Maximum
$targetYMax = $targetYMin + 2.0 * $half

$newSvg = $svg
foreach ($line in $xs) { $newSvg = $newSvg.Replace($line.Raw, '') }
$sb = New-Object System.Text.StringBuilder
foreach ($m in $marks) {
  $x1 = $m.Cx - $half; $x2 = $m.Cx + $half
  [void]$sb.Append(('<line style="stroke:#000000;stroke-width:{0};" x1="{1}" x2="{2}" y1="{3}" y2="{4}"/>' -f $stroke, $x1, $x2, $targetYMin, $targetYMax))
  [void]$sb.Append(('<line style="stroke:#000000;stroke-width:{0};" x1="{1}" x2="{2}" y1="{3}" y2="{4}"/>' -f $stroke, $x1, $x2, $targetYMax, $targetYMin))
  if ($m.YMin -lt ($targetYMin - 1)) {
    [void]$sb.Append(('<line style="stroke:#000000;stroke-width:1;stroke-dasharray:2.0,2.0;" x1="{0}" x2="{0}" y1="{1}" y2="{2}"/>' -f $m.Cx, $m.YMin, $targetYMin))
  }
}
$newH = [math]::Ceiling($targetYMax + 8)
$newSvg = $newSvg.Replace('</g></svg>', $sb.ToString() + '</g></svg>')
$newSvg = [regex]::Replace($newSvg, 'height="[\d.]+px"', ('height="{0}px"' -f $newH))
$newSvg = [regex]::Replace($newSvg, 'height:[\d.]+px', ('height:{0}px' -f $newH))
$newSvg = [regex]::Replace($newSvg, 'viewBox="0 0 ([\d.]+) [\d.]+"', ('viewBox="0 0 $1 {0}"' -f $newH))
[System.IO.File]::WriteAllText("$PSScriptRoot\Medora_Sequence.svg", $newSvg)

$edge = @(
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { throw "Edge/Chrome not found for SVG rasterize" }

$svgPath = (Resolve-Path "$PSScriptRoot\Medora_Sequence.svg").Path
$uri = ([Uri]$svgPath).AbsoluteUri
$shot = Join-Path $PSScriptRoot "_svg_shot.png"
if (Test-Path $shot) { Remove-Item $shot -Force }
$winW = [int]([math]::Ceiling($svgW) + 40)
$winH = [int]([math]::Ceiling($newH) + 40)
& $edge --headless --disable-gpu --hide-scrollbars --window-size="$winW,$winH" --screenshot="$shot" $uri | Out-Null
$deadline = (Get-Date).AddSeconds(8)
while (-not (Test-Path $shot)) {
  if ((Get-Date) -gt $deadline) { throw "Edge screenshot failed" }
  Start-Sleep -Milliseconds 200
}

Copy-Item -Force $shot Medora_Sequence.png
Copy-Item -Force $shot fig_sequence.png
Copy-Item -Force $shot Medora_Sequence_preview.png
Remove-Item $shot -ErrorAction SilentlyContinue
Write-Output ("OK: SVG->PNG with {0} thin X at y={1}" -f $marks.Count, $targetYMin)
