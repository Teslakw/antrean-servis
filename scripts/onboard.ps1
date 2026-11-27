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

$profile = switch ($Member) {
    'mangde' { 'docs/team/mangde.md' }
    'mahesa' { 'docs/team/mahesa.md' }
    'owner' { 'docs/team/teslakw.md' }
}

$prompt = "Baca AGENTS.md, docs/team/AI-GUIDE.md, dan $profile. Saya $Member. Jalankan .\scripts\check-ticket.ps1 untuk tiket yang saya pilih. Kalau belum boleh, jelaskan tiket mana yang harus selesai. Kalau boleh, jelaskan langkahnya sesuai profil saya, lalu bimbing saya sampai pull request dibuka. Jangan mulai tiket berikutnya sebelum PR saya dapat label lulus."

Write-Host ''
Write-Host '5. Tempel prompt ini ke AI kamu' -ForegroundColor Cyan
Write-Host ''
Write-Host $prompt -ForegroundColor Yellow
Write-Host ''
Write-Host "Repo: https://github.com/$repo" -ForegroundColor DarkGray
Write-Host 'Panduan lengkap: docs/team/START-HERE.md' -ForegroundColor DarkGray
Write-Host ''
