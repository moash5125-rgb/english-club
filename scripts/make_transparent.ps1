Add-Type -AssemblyName System.Drawing

$itemsDir = "assets\phonics\items"
$files = Get-ChildItem -Path $itemsDir -Filter "*.png"
Write-Host "Found $($files.Count) items to process"

foreach ($f in $files) {
    # Read bytes into memory stream so file is not locked
    $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
    $ms = New-Object System.IO.MemoryStream(,$bytes)
    $bmp = [System.Drawing.Bitmap]::FromStream($ms)
    $w = $bmp.Width
    $h = $bmp.Height
    
    $target = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    
    # Sample corner pixels to find background color
    $c1 = $bmp.GetPixel(0, 0)
    $c2 = $bmp.GetPixel($w - 1, 0)
    $c3 = $bmp.GetPixel(0, $h - 1)
    $c4 = $bmp.GetPixel($w - 1, $h - 1)
    
    $bgR = ($c1.R + $c2.R + $c3.R + $c4.R) / 4.0
    $bgG = ($c1.G + $c2.G + $c3.G + $c4.G) / 4.0
    $bgB = ($c1.B + $c2.B + $c3.B + $c4.B) / 4.0

    for ($y = 0; $y -lt $h; $y++) {
        for ($x = 0; $x -lt $w; $x++) {
            $p = $bmp.GetPixel($x, $y)
            
            $dist = [Math]::Sqrt([Math]::Pow($p.R - $bgR, 2) + [Math]::Pow($p.G - $bgG, 2) + [Math]::Pow($p.B - $bgB, 2))
            $lum = (0.299 * $p.R + 0.587 * $p.G + 0.114 * $p.B)
            
            # If close to corner background color or near-white paper tint
            if ($dist -lt 40 -or ($lum -gt 238 -and $dist -lt 75)) {
                $target.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, 255, 255, 255))
            } elseif ($dist -lt 55) {
                $alpha = [int]((($dist - 40) / 15.0) * 255)
                if ($alpha -gt 255) { $alpha = 255 }
                if ($alpha -lt 0) { $alpha = 0 }
                $target.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($alpha, $p.R, $p.G, $p.B))
            } else {
                $target.SetPixel($x, $y, $p)
            }
        }
    }
    
    $bmp.Dispose()
    $ms.Dispose()
    $target.Save($f.FullName, [System.Drawing.Imaging.ImageFormat]::Png)
    $target.Dispose()
}

Write-Host "SUCCESS: Cleaned and made transparent all $($files.Count) vocabulary items!"
