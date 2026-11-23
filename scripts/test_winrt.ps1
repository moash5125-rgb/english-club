Add-Type -AssemblyName System.Runtime.WindowsRuntime
Add-Type -AssemblyName System.Drawing
[Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Pdf.PdfDocument, Windows.Data.Pdf, ContentType = WindowsRuntime] | Out-Null

function Await($asyncOp) {
    $asTaskGeneric = [System.WindowsRuntimeSystemExtensions].GetMethods() | ? { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.IsGenericMethod } | Select-Object -First 1
    $targetType = $asyncOp.GetType().GetInterfaces() | ? { $_.IsGenericType -and $_.GetGenericTypeDefinition().Name -match 'IAsyncOperation' } | % { $_.GetGenericArguments()[0] }
    if ($targetType) {
        $method = $asTaskGeneric.MakeGenericMethod($targetType)
        $task = $method.Invoke($null, @($asyncOp))
        $task.Wait()
        return $task.Result
    }
    $asTaskAction = [System.WindowsRuntimeSystemExtensions].GetMethods() | ? { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and -not $_.IsGenericMethod } | Select-Object -First 1
    $task = $asTaskAction.Invoke($null, @($asyncOp))
    $task.Wait()
    return $null
}

$pdfPath = [System.IO.Path]::GetFullPath("$env:USERPROFILE\.gemini\antigravity\brain\0ecfb999-7bca-4d8f-bd0b-487fe126933f\.user_uploaded\media_1795302353462_313be6ee.pdf")
$file = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($pdfPath))
$doc = Await ([Windows.Data.Pdf.PdfDocument]::LoadFromFileAsync($file))
Write-Host "PDF Pages Count: $($doc.PageCount)"
