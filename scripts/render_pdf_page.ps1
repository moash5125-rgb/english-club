param(
    [string]$PdfPath,
    [int]$PageIndex = 0,
    [string]$OutputPath
)

Add-Type -AssemblyName System.Drawing
[Windows.Data.Pdf.PdfDocument, Windows.Data.Pdf, ContentType = WindowsRuntime] | Out-Null
[Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime] | Out-Null

$file = [Windows.Storage.StorageFile]::GetFileFromPathAsync($PdfPath).GetAwaiter().GetResult()
$doc = [Windows.Data.Pdf.PdfDocument]::LoadFromFileAsync($file).GetAwaiter().GetResult()
$page = $doc.GetPage($PageIndex)

$renderOptions = New-Object Windows.Data.Pdf.PdfPageRenderOptions
# High-res rendering: set destination width to 2000px
$renderOptions.DestinationWidth = 2000

$memStream = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
$page.RenderToStreamAsync($memStream, $renderOptions).GetAwaiter().GetResult()

$netStream = [System.IO.WindowsRuntimeStreamExtensions]::AsStream($memStream)
$img = [System.Drawing.Image]::FromStream($netStream)
$img.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$img.Dispose()
$netStream.Dispose()
Write-Host "Saved page $PageIndex to $OutputPath ($($img.Width)x$($img.Height))"
