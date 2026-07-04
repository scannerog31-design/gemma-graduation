# PATA LINK AUTOMATIC - Bonyeza mara mbili au run kwenye PowerShell
# Itajaribu kupandisha website na kukupa link

$ErrorActionPreference = "Stop"
$folder = Split-Path -Parent $MyInvocation.MyCommand.Path
$zipPath = Join-Path $env:TEMP "gemma-gift.zip"

Write-Host ""
Write-Host "  GEMMA - Inapandisha website..." -ForegroundColor Magenta
Write-Host ""

# Tengeneza ZIP
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
$files = Get-ChildItem -LiteralPath $folder -File | Where-Object { $_.Name -notmatch '\.(bat|ps1|txt)$' }
Compress-Archive -Path $files.FullName -DestinationPath $zipPath -Force
Write-Host "  ZIP imetengenezwa ($([math]::Round((Get-Item $zipPath).Length/1MB, 1)) MB)" -ForegroundColor Gray

# Jaribu FreeKit
try {
    $boundary = [System.Guid]::NewGuid().ToString()
    $fileBytes = [System.IO.File]::ReadAllBytes($zipPath)
    $fileName = "gemma-gift.zip"

    $bodyLines = @(
        "--$boundary",
        "Content-Disposition: form-data; name=`"file`"; filename=`"$fileName`"",
        "Content-Type: application/zip",
        "",
        [System.Text.Encoding]::GetEncoding("ISO-8859-1").GetString($fileBytes),
        "--$boundary--"
    )
    $body = $bodyLines -join "`r`n"

    $response = Invoke-RestMethod -Uri "https://freekit.dev/api/v1/sites" -Method Post -ContentType "multipart/form-data; boundary=$boundary" -Body $body -TimeoutSec 120

    if ($response.url) {
        Write-Host ""
        Write-Host "  ============================================" -ForegroundColor Green
        Write-Host "  LINK YAKO (mtumie Gemma):" -ForegroundColor Green
        Write-Host "  $($response.url)" -ForegroundColor Yellow
        Write-Host "  ============================================" -ForegroundColor Green
        Write-Host ""
        $response.url | Set-Clipboard
        Write-Host "  Link imecopy kwenye clipboard!" -ForegroundColor Cyan
        Start-Process $response.url
        Read-Host "  Bonyeza Enter kumaliza"
        exit 0
    }
} catch {
    Write-Host "  Auto-upload haikufanya kazi: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "  Fungua Netlify Drop manually..." -ForegroundColor Cyan
Start-Process "https://app.netlify.com/drop"
Start-Process explorer.exe -ArgumentList $folder
Read-Host "  Drag folder GEMA kwenye Netlify, kisha Enter"
