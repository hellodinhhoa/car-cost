# Chạy CarCost trên thiết bị Android hoặc iOS (ưu tiên mobile)
$ErrorActionPreference = "Stop"
$AppDir = Join-Path $PSScriptRoot "..\app"
Set-Location $AppDir

Write-Host "=== Thiet bi Flutter ===" -ForegroundColor Cyan
flutter devices

$devices = flutter devices --machine 2>$null | ConvertFrom-Json
$mobile = $devices | Where-Object {
    $_.targetPlatform -match "android|ios" -and $_.emulator -eq $false -or $_.emulator -eq $true
} | Where-Object { $_.targetPlatform -match "android|ios" }

$phone = $devices | Where-Object { $_.targetPlatform -match "android|ios" } | Select-Object -First 1

if (-not $phone) {
    Write-Host ""
    Write-Host "Khong tim thay thiet bi Android/iOS." -ForegroundColor Yellow
    Write-Host "  - Android: bat USB debugging, cap USB, hoac: flutter emulators --launch <ten>"
    Write-Host "  - iOS: can macOS + Xcode + iPhone ket noi"
    Write-Host ""
    Write-Host "Kiem tra: flutter doctor"
    exit 1
}

$id = $phone.id
Write-Host ""
Write-Host "Chay tren: $($phone.name) ($id)" -ForegroundColor Green
flutter pub get
flutter run -d $id
