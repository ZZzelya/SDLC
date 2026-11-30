# Render 04_sequence.puml and align destroy X marks on one horizontal line.
# Usage: powershell -File render_sequence.ps1
$ErrorActionPreference = 'Stop'
[System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::InvariantCulture
Add-Type -AssemblyName System.Drawing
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

$half = 9.0
$targetYMin = ($marks | ForEach-Object { $_.YMin } | Measure-Object -Maximum).Maximum
$targetYMax = $targetYMin + 2.0 * $half

$newSvg = $svg
foreach ($line in $xs) { $newSvg = $newSvg.Replace($line.Raw, '') }
$sb = New-Object System.Text.StringBuilder
foreach ($m in $marks) {
  $x1 = $m.Cx - $half; $x2 = $m.Cx + $half
  [void]$sb.Append(('<line style="stroke:#000000;stroke-width:2;" x1="{0}" x2="{1}" y1="{2}" y2="{3}"/>' -f $x1, $x2, $targetYMin, $targetYMax))
  [void]$sb.Append(('<line style="stroke:#000000;stroke-width:2;" x1="{0}" x2="{1}" y1="{2}" y2="{3}"/>' -f $x1, $x2, $targetYMax, $targetYMin))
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

$fs = [System.IO.File]::Open("$PSScriptRoot\Medora_Sequence.png", 'Open', 'ReadWrite', 'None')
$bmp = New-Object System.Drawing.Bitmap $fs
$sx = $bmp.Width / $svgW
$sy = $bmp.Height / $svgH
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'None'
$penX = New-Object System.Drawing.Pen ([System.Drawing.Color]::Black), ([single](2.0 * $sx))
$penDash = New-Object System.Drawing.Pen ([System.Drawing.Color]::Black), ([single](1.0 * $sx))
$penDash.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Custom
$penDash.DashPattern = [single[]]@([single](2.0 * $sx), [single](2.0 * $sx))

foreach ($m in $marks) {
  $l = [int](($m.Cx - $half - 6) * $sx)
  $r = [int](($m.Cx + $half + 6) * $sx)
  $t = [int]($m.YMin * $sy) - 3
  $b = [int]($targetYMax * $sy) + [int](10 * $sy)
  $g.FillRectangle([System.Drawing.Brushes]::White, $l, $t, ($r - $l), ($b - $t))
}
foreach ($m in $marks) {
  $cx = [single]($m.Cx * $sx)
  $y0 = [single]($m.YMin * $sy)
  $ty0 = [single]($targetYMin * $sy)
  $ty1 = [single]($targetYMax * $sy)
  $hx = [single]($half * $sx)
  if ($m.YMin -lt ($targetYMin - 1)) { $g.DrawLine($penDash, $cx, $y0, $cx, $ty0) }
  $g.DrawLine($penX, ($cx - $hx), $ty0, ($cx + $hx), $ty1)
  $g.DrawLine($penX, ($cx - $hx), $ty1, ($cx + $hx), $ty0)
}
$g.Dispose(); $penX.Dispose(); $penDash.Dispose()
$tmp = "$PSScriptRoot\_aligned.png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose(); $fs.Dispose()
Copy-Item -Force $tmp Medora_Sequence.png
Copy-Item -Force $tmp fig_sequence.png
Copy-Item -Force $tmp Medora_Sequence_preview.png
Remove-Item $tmp -ErrorAction SilentlyContinue
Write-Output ("OK: {0} destroy marks aligned at y={1}" -f $marks.Count, $targetYMin)
