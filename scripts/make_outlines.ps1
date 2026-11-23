Add-Type -AssemblyName System.Drawing

$outDir = "assets\phonics\outlines"
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force }

$keys = @('apple', 'bear', 'cat', 'duck', 'elephant', 'fish', 'lion', 'sun')

foreach ($k in $keys) {
    $srcPath = "assets\phonics\items\$k.png"
    if (Test-Path $srcPath) {
        $bytes = [System.IO.File]::ReadAllBytes($srcPath)
        $ms = New-Object System.IO.MemoryStream(,$bytes)
        $src = [System.Drawing.Bitmap]::FromStream($ms)
        $w = $src.Width
        $h = $src.Height

        $out = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)

        # Sobel edge detection to generate crisp coloring book outlines
        for ($y = 1; $y -lt ($h - 1); $y++) {
            for ($x = 1; $x -lt ($w - 1); $x++) {
                $p = $src.GetPixel($x, $y)
                if ($p.A -lt 30) {
                    $out.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, 0, 0, 0))
                    continue
                }

                # Grayscale luminance of 3x3 neighborhood
                $l00 = (0.299 * $src.GetPixel($x - 1, $y - 1).R + 0.587 * $src.GetPixel($x - 1, $y - 1).G + 0.114 * $src.GetPixel($x - 1, $y - 1).B)
                $l01 = (0.299 * $src.GetPixel($x, $y - 1).R + 0.587 * $src.GetPixel($x, $y - 1).G + 0.114 * $src.GetPixel($x, $y - 1).B)
                $l02 = (0.299 * $src.GetPixel($x + 1, $y - 1).R + 0.587 * $src.GetPixel($x + 1, $y - 1).G + 0.114 * $src.GetPixel($x + 1, $y - 1).B)

                $l10 = (0.299 * $src.GetPixel($x - 1, $y).R + 0.587 * $src.GetPixel($x - 1, $y).G + 0.114 * $src.GetPixel($x - 1, $y).B)
                $l12 = (0.299 * $src.GetPixel($x + 1, $y).R + 0.587 * $src.GetPixel($x + 1, $y).G + 0.114 * $src.GetPixel($x + 1, $y).B)

                $l20 = (0.299 * $src.GetPixel($x - 1, $y + 1).R + 0.587 * $src.GetPixel($x - 1, $y + 1).G + 0.114 * $src.GetPixel($x - 1, $y + 1).B)
                $l21 = (0.299 * $src.GetPixel($x, $y + 1).R + 0.587 * $src.GetPixel($x, $y + 1).G + 0.114 * $src.GetPixel($x, $y + 1).B)
                $l22 = (0.299 * $src.GetPixel($x + 1, $y + 1).R + 0.587 * $src.GetPixel($x + 1, $y + 1).G + 0.114 * $src.GetPixel($x + 1, $y + 1).B)

                # Check edge with transparency (silhouette edge)
                $aLeft = $src.GetPixel($x - 1, $y).A
                $aRight = $src.GetPixel($x + 1, $y).A
                $aTop = $src.GetPixel($x, $y - 1).A
                $aBottom = $src.GetPixel($x, $y + 1).A
                $isSilhouette = ($aLeft -lt 30 -or $aRight -lt 30 -or $aTop -lt 30 -or $aBottom -lt 30)

                $gx = (-$l00 + $l02 - 2 * $l10 + 2 * $l12 - $l20 + $l22)
                $gy = (-$l00 - 2 * $l01 - $l02 + $l20 + 2 * $l21 + $l22)
                $magnitude = [Math]::Sqrt($gx * $gx + $gy * $gy)

                if ($isSilhouette -or $magnitude -gt 60) {
                    # Dark slate outline for coloring book
                    $out.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(235, 30, 41, 59))
                } else {
                    # Transparent interior ready to be filled/painted
                    $out.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0, 255, 255, 255))
                }
            }
        }

        $destPath = "$outDir\$k`_outline.png"
        $out.Save($destPath, [System.Drawing.Imaging.ImageFormat]::Png)
        $out.Dispose()
        $src.Dispose()
        $ms.Dispose()
    }
}
Write-Host "Created transparent line-art outlines for coloring pages!"
