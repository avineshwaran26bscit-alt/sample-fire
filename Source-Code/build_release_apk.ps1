# One-click release build script for Firewise Awareness (Android APK + AAB)
$ErrorActionPreference = "Stop"

$sourceDir = $PSScriptRoot
$repoRoot = Split-Path -Parent $sourceDir
$apkDir = Join-Path $repoRoot "apk"

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: Flutter SDK is not installed or not on PATH." -ForegroundColor Red
    Write-Host "Install Flutter + Android Studio, restart PowerShell, and re-run this script."
    exit 1
}

Push-Location $sourceDir
try {
    Write-Host "=== 1. flutter pub get ===" -ForegroundColor Cyan
    flutter pub get

    Write-Host "=== 2. flutter analyze ===" -ForegroundColor Cyan
    flutter analyze

    Write-Host "=== 3. flutter test ===" -ForegroundColor Cyan
    flutter test

    Write-Host "=== 4. flutter build apk --release ===" -ForegroundColor Cyan
    flutter build apk --release

    Write-Host "=== 5. flutter build appbundle --release ===" -ForegroundColor Cyan
    flutter build appbundle --release

    New-Item -ItemType Directory -Force -Path $apkDir | Out-Null
    $apkSrc = Join-Path $sourceDir "build\app\outputs\flutter-apk\app-release.apk"
    $aabSrc = Join-Path $sourceDir "build\app\outputs\bundle\release\app-release.aab"
    $apkDst = Join-Path $apkDir "firewise_awareness-1.0.0.apk"
    $aabDst = Join-Path $apkDir "firewise_awareness-1.0.0.aab"

    Copy-Item $apkSrc $apkDst -Force
    Copy-Item $aabSrc $aabDst -Force

    Write-Host "`nBUILD COMPLETE!" -ForegroundColor Green
    Get-Item $apkDst, $aabDst | Select-Object Name, @{N='SizeMB';E={[math]::Round($_.Length/1MB,2)}} | Format-Table -AutoSize
} finally {
    Pop-Location
}
