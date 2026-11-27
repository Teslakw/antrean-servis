param(
    [ValidateSet('mangde', 'mahesa', 'owner')]
    [string]$Member
)

$ErrorActionPreference = 'Stop'
$repo = 'Teslakw/antrean-servis'
$project = Split-Path -Parent $PSScriptRoot
Set-Location $project

if (-not $Member) {
    Write-Host 'Pilih nama kamu:'
    Write-Host '  1. mangde'
    Write-Host '  2. mahesa'
    Write-Host '  3. owner'
    $choice = Read-Host 'Ketik 1, 2, atau 3'
    $Member = switch ($choice) {
        '1' { 'mangde' }
        '2' { 'mahesa' }
        '3' { 'owner' }
        default { throw 'Pilihan tidak dikenal.' }
    }
}

Write-Host ''
Write-Host '1. Memeriksa Flutter' -ForegroundColor Cyan
try {
    flutter --version | Select-Object -First 1
} catch {
    throw 'Flutter tidak ditemukan. Pasang Flutter dulu, lalu jalankan lagi.'
}

Write-Host ''
Write-Host '2. Memeriksa GitHub CLI' -ForegroundColor Cyan
$auth = gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
    throw 'GitHub CLI belum login. Jalankan: gh auth login'
}
Write-Host 'GitHub CLI siap.' -ForegroundColor Green

Write-Host ''
Write-Host '3. Memasang dependency' -ForegroundColor Cyan
flutter pub get

Write-Host ''
Write-Host '4. Mencari tiket yang bisa dimulai' -ForegroundColor Cyan
& (Join-Path $PSScriptRoot 'next-ticket.ps1') -Member $Member

Write-Host ''
Write-Host '5. Brief untuk AI kamu' -ForegroundColor Cyan
& (Join-Path $PSScriptRoot 'ai-brief.ps1') -Member $Member
Write-Host "Repo: https://github.com/$repo" -ForegroundColor DarkGray
Write-Host 'Panduan lengkap: docs/team/START-HERE.md' -ForegroundColor DarkGray
Write-Host ''
