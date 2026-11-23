Add-Type -AssemblyName System.Drawing

$itemsDir = "assets\phonics\items"
if (!(Test-Path $itemsDir)) {
    New-Item -ItemType Directory -Path $itemsDir -Force | Out-Null
}

$lvl4Map = @{
    2 = @('blanket', 'clock', 'flag', 'glass', 'plane', 'slide')
    3 = @('bread', 'crab', 'drum', 'frog', 'grapes', 'truck')
    4 = @('snail', 'spoon', 'star', 'swan', 'sweater', 'spider')
    5 = @('chair', 'chick', 'watch', 'sheep', 'ship', 'shell')
    6 = @('three', 'whale', 'wheel', 'whistle', 'phone', 'dolphin')
    7 = @('knight', 'wreath', 'lamb', 'duck', 'queen', 'quilt')
    8 = @('tent', 'bank', 'ring', 'swing', 'pond', 'bell')
    9 = @('belt', 'lamp', 'desk', 'nest', 'circus', 'giraffe')
}

$lvl5Map = @{
    2 = @('car', 'star', 'park', 'farm', 'horse', 'corn')
    3 = @('bird', 'girl', 'turtle', 'nurse', 'purse') # 5 items
    4 = @('coin', 'point', 'boil', 'boy', 'toy', 'royal')
    5 = @('house', 'mouse', 'cloud', 'cow', 'owl', 'town')
    6 = @('book', 'moon', 'spoon', 'saw', 'claw', 'straw')
    7 = @('city', 'pencil', 'giraffe', 'gem', 'bridge', 'badge')
    8 = @('knight', 'wrap', 'lamb', 'comb', 'ghost', 'key')
}

function ProcessStripClean($stripPath, $words) {
    if (!(Test-Path $stripPath)) {
        Write-Warning "Strip not found: $stripPath"
        return
    }

    $bytes = [System.IO.File]::ReadAllBytes($stripPath)
    $ms = New-Object System.IO.MemoryStream(,$bytes)
    $stripBmp = [System.Drawing.Bitmap]::FromStream($ms)
    
    $w = $stripBmp.Width
    $h = $stripBmp.Height
    $n = $words.Length
    $itemW = [double]$w / $n
    
    Write-Host "Processing $stripPath ($w x $h), $n items, item width: $itemW"

    for ($i = 0; $i -lt $n; $i++) {
        $word = $words[$i]
        $outPath = Join-Path $itemsDir "$word.png"
        
        # Apply safety margin of 12px from neighbor boundary
        $leftMargin = if ($i -gt 0) { 12 } else { 0 }
        $rightMargin = if ($i -lt ($n - 1)) { 12 } else { 0 }

        $srcX = [int]($i * $itemW + $leftMargin)
        $cropW = [int]($itemW - $leftMargin - $rightMargin)
        $cropH = $h

        $itemBmp = New-Object System.Drawing.Bitmap $cropW, $cropH, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($itemBmp)
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        
        $srcRect = New-Object System.Drawing.Rectangle $srcX, 0, $cropW, $cropH
        $dstRect = New-Object System.Drawing.Rectangle 0, 0, $cropW, $cropH
        $g.DrawImage($stripBmp, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
        $g.Dispose()

        # Sample background from multiple edge points
        $c1 = $itemBmp.GetPixel(3, 3)
        $c2 = $itemBmp.GetPixel($cropW - 4, 3)
        $c3 = $itemBmp.GetPixel(3, $cropH - 4)
        $c4 = $itemBmp.GetPixel($cropW - 4, $cropH - 4)
        $bgR = ($c1.R + $c2.R + $c3.R + $c4.R) / 4.0
        $bgG = ($c1.G + $c2.G + $c3.G + $c4.G) / 4.0
        $bgB = ($c1.B + $c2.B + $c3.B + $c4.B) / 4.0

        for ($y = 0; $y -lt $cropH; $y++) {
            for ($x = 0; $x -lt $cropW; $x++) {
                $p = $itemBmp.GetPixel($x, $y)
                $dr = [Math]::Abs($p.R - $bgR)
                $dg = [Math]::Abs($p.G - $bgG)
                $db = [Math]::Abs($p.B - $bgB)
                $dist = [Math]::Sqrt($dr*$dr + $dg*$dg + $db*$db)
                
                # Turn background into transparent
                if ($dist -lt 30 -or ($p.R -gt 243 -and $p.G -gt 243 -and $p.B -gt 240)) {
                    $itemBmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, 255, 255, 255))
                } elseif ($dist -lt 48) {
                    $alpha = [int]((($dist - 30) / 18.0) * 255)
                    $itemBmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($alpha, $p.R, $p.G, $p.B))
                }
            }
        }

        # Auto-crop bounding box
        $minX = $cropW; $maxX = 0; $minY = $cropH; $maxY = 0
        for ($y = 0; $y -lt $cropH; $y += 2) {
            for ($x = 0; $x -lt $cropW; $x += 2) {
                if ($itemBmp.GetPixel($x, $y).A -gt 20) {
                    if ($x -lt $minX) { $minX = $x }
                    if ($x -gt $maxX) { $maxX = $x }
                    if ($y -lt $minY) { $minY = $y }
                    if ($y -gt $maxY) { $maxY = $y }
                }
            }
        }

        if ($maxX -gt $minX -and $maxY -gt $minY) {
            $pad = 6
            $bbX = [Math]::Max(0, $minX - $pad)
            $bbY = [Math]::Max(0, $minY - $pad)
            $bbW = [Math]::Min($cropW - $bbX, ($maxX - $minX) + ($pad * 2))
            $bbH = [Math]::Min($cropH - $bbY, ($maxY - $minY) + ($pad * 2))

            $finalBmp = New-Object System.Drawing.Bitmap $bbW, $bbH, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $fg = [System.Drawing.Graphics]::FromImage($finalBmp)
            $fg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $fSrc = New-Object System.Drawing.Rectangle $bbX, $bbY, $bbW, $bbH
            $fDst = New-Object System.Drawing.Rectangle 0, 0, $bbW, $bbH
            $fg.DrawImage($itemBmp, $fDst, $fSrc, [System.Drawing.GraphicsUnit]::Pixel)
            $fg.Dispose()
            $itemBmp.Dispose()

            $finalBmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
            $finalBmp.Dispose()
        } else {
            $itemBmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
            $itemBmp.Dispose()
        }
        Write-Host "  -> Saved clean $outPath"
    }

    $stripBmp.Dispose()
    $ms.Dispose()
}

Write-Host "=== Slicing Level 4 Strips ==="
foreach ($key in ($lvl4Map.Keys | Sort-Object)) {
    $stripPath = "assets\phonics\p2_strip_$key.jpg"
    ProcessStripClean $stripPath $lvl4Map[$key]
}

Write-Host "=== Slicing Level 5 Strips ==="
foreach ($key in ($lvl5Map.Keys | Sort-Object)) {
    $stripPath = "assets\phonics\p1_strip_$key.jpg"
    ProcessStripClean $stripPath $lvl5Map[$key]
}

Write-Host "Completed Level 4 & 5 extraction!"
