# Đổi tài khoản GitHub cho repo CarCost (chỉ thư mục này)
# Chạy: .\scripts\setup-github-account.ps1
# Hoặc: .\scripts\setup-github-account.ps1 -Account hellodinhhoa -UseSsh

param(
    [string]$Account = "hellodinhhoa",
    [string]$Repo = "car-cost",
    [switch]$UseSsh
)

$ErrorActionPreference = "Stop"
$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root

Write-Host "=== CarCost: doi GitHub account ===" -ForegroundColor Cyan
Write-Host "Tai khoan muc tieu: $Account" -ForegroundColor Green
Write-Host ""

# 1. Xoa credential GitHub cu (Windows) — tranh dung hoanguyen-datag
Write-Host "[1/4] Xoa credential GitHub cu trong Windows..." -ForegroundColor Yellow
$targets = @(
    "git:https://github.com",
    "LegacyGeneric:target=git:https://github.com",
    "gh:github.com:",
    "GitHub - https://api.github.com/$Account"
)
foreach ($t in $targets) {
    cmdkey /delete:$t 2>$null | Out-Null
}
# Git Credential Manager (GCM)
if (Get-Command git -ErrorAction SilentlyContinue) {
    @"
protocol=https
host=github.com

"@ | git credential reject 2>$null
}
Write-Host "  Da xoa (neu co). Lan push tiep theo se hoi dang nhap lai." -ForegroundColor Gray

# 2. Remote origin cho repo nay
Write-Host "[2/4] Cap nhat remote origin..." -ForegroundColor Yellow
if ($UseSsh) {
    $url = "git@github.com:${Account}/${Repo}.git"
} else {
    $url = "https://github.com/${Account}/${Repo}.git"
}
git remote set-url origin $url
Write-Host "  origin -> $url" -ForegroundColor Gray

# 3. Chi danh commit author CHO REPO NAY (khong doi global)
Write-Host "[3/4] Goi y: dat ten/email commit cho repo nay (tuy chon):" -ForegroundColor Yellow
Write-Host @"

  git config --local user.name ""Ten hien thi""
  git config --local user.email ""email-tren-github@users.noreply.github.com""

  Email noreply: https://github.com/settings/emails
"@ -ForegroundColor Gray

# 4. Huong dan push
Write-Host "[4/4] Push len GitHub:" -ForegroundColor Yellow
if ($UseSsh) {
    Write-Host @"

  - Can SSH key da add vao GitHub ($Account):
    https://github.com/settings/keys
  - Test: ssh -T git@github.com
  - Push: git push -u origin master

"@ -ForegroundColor White
} else {
    Write-Host @"

  HTTPS — lan dau push se mo cua so dang nhap:
  - Chon dang nhap bang tai khoan: $Account
  - Hoac dung Personal Access Token (PAT): https://github.com/settings/tokens

  git push -u origin master

"@ -ForegroundColor White
}

Write-Host "Xong cau hinh remote. Chay lenh push o tren sau khi dang nhap dung account." -ForegroundColor Green
