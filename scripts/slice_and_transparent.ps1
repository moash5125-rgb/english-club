Add-Type -AssemblyName System.Drawing

$itemsDir = "assets\phonics\items"
if (!(Test-Path $itemsDir)) {
    New-Item -ItemType Directory -Path $itemsDir -Force | Out-Null
}

$lvl2Map = @{
    2 = @('ram', 'jam', 'fan', 'pan', 'can', 'cat')
    3 = @('bag', 'cap', 'map', 'bat', 'rat', 'hat')
    4 = @('web', 'egg', 'jet', 'net', 'hen', 'bed')
    5 = @('bib', 'zip', 'kid', 'lid', 'pig', 'nib')
    6 = @('pin', 'fin', 'fig', 'wig', 'bin', 'six')
    7 = @('octopus', 'pot', 'top', 'mop', 'hop', 'pop')
    8 = @('bug', 'rug', 'mug', 'jug', 'cup', 'pup')
    9 = @('nut', 'hut', 'tub', 'cub', 'sub', 'bun')
}

$lvl3Map = @{
    2 = @('cake', 'lake', 'game', 'gate', 'wave', 'tape')
    3 = @('bike', 'kite', 'pine', 'five', 'lime', 'hive')
    4 = @('bone', 'rose', 'rope', 'cube', 'tube', 'mule')
    5 = @('rain', 'train', 'snail', 'mail', 'hay', 'tray')
    6 = @('bee', 'tree', 'leaf', 'peach', 'key', 'monkey')
    7 = @('light', 'night', 'pie', 'tie', 'fly', 'sky')
    8 = @('boat', 'coat', 'goat', 'soap', 'bow', 'snow')
    9 = @('blue', 'glue', 'fruit', 'juice', 'moon', 'spoon')
}

function ProcessStrip($stripPath, $words) {
    if (!(Test-Path $stripPath)) {
        Write-Warning "Strip not found: $stripPath"
        return
    }

    $bytes = [System.IO.File]::ReadAllBytes($stripPath)
    $ms = New-Object System.IO.MemoryStream(,$bytes)
    $stripBmp = [System.Drawing.Bitmap]::FromStream($ms)
    
    $w = $stripBmp.Width
    $h = $stripBmp.Height
    $itemW = [int]($w / 6)
    
    Write-Host "Processing $stripPath ($w x $h), item width: $itemW"

    for ($i = 0; $i -lt 6; $i++) {
        $word = $words[$i]
        $outPath = Join-Path $itemsDir "$word.png"
        
        $srcX = $i * $itemW
        # Slight margin crop to avoid neighboring item bleed
        $cropW = $itemW
        $cropH = $h

        $itemBmp = New-Object System.Drawing.Bitmap $cropW, $cropH, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($itemBmp)
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        
        $srcRect = New-Object System.Drawing.Rectangle $srcX, 0, $cropW, $cropH
        $dstRect = New-Object System.Drawing.Rectangle 0, 0, $cropW, $cropH
        $g.DrawImage($stripBmp, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
        $g.Dispose()

        # Apply smart transparency: remove background (white/near-white/light gray)
        # Sample background from top corners
        $c1 = $itemBmp.GetPixel(4, 4)
        $c2 = $itemBmp.GetPixel($cropW - 5, 4)
        $bgR = ($c1.R + $c2.R) / 2.0
        $bgG = ($c1.G + $c2.G) / 2.0
        $bgB = ($c1.B + $c2.B) / 2.0

        for ($y = 0; $y -lt $cropH; $y++) {
            for ($x = 0; $x -lt $cropW; $x++) {
                $p = $itemBmp.GetPixel($x, $y)
                $dr = [Math]::Abs($p.R - $bgR)
                $dg = [Math]::Abs($p.G - $bgG)
                $db = [Math]::Abs($p.B - $bgB)
                $dist = [Math]::Sqrt($dr*$dr + $dg*$dg + $db*$db)
                
                # Near background or near-white (R>245, G>245, B>245)
                if ($dist -lt 28 -or ($p.R -gt 246 -and $p.G -gt 246 -and $p.B -gt 246)) {
                    $itemBmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, 255, 255, 255))
                } elseif ($dist -lt 45) {
                    $alpha = [int]((($dist - 28) / 17.0) * 255)
                    $itemBmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($alpha, $p.R, $p.G, $p.B))
                }
            }
        }

        $itemBmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
        $itemBmp.Dispose()
        Write-Host "  -> Saved $outPath"
    }

    $stripBmp.Dispose()
    $ms.Dispose()
}

Write-Host "=== Slicing Level 2 Strips ==="
foreach ($stripNum in 2..9) {
    $stripPath = "assets\phonics\lvl2_strip_$stripNum.jpg"
    $words = $lvl2Map[$stripNum]
    ProcessStrip $stripPath $words
}

Write-Host "=== Slicing Level 3 Strips ==="
foreach ($stripNum in 2..9) {
    $stripPath = "assets\phonics\lvl3_strip_$stripNum.jpg"
    $words = $lvl3Map[$stripNum]
    ProcessStrip $stripPath $words
}
Write-Host "Done! All Level 2 and Level 3 images sliced and transparency processed."
