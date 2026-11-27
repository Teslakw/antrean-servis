param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('mangde', 'mahesa', 'owner')]
    [string]$Member
)

$ErrorActionPreference = 'Stop'
$repo = 'Teslakw/antrean-servis'
$display = @{ mangde = 'Mangde'; mahesa = 'Mahesa'; owner = 'Teslakw' }[$Member]
$profile = @{ mangde = 'docs/team/mangde.md'; mahesa = 'docs/team/mahesa.md'; owner = 'docs/team/teslakw.md' }[$Member]
$issueCache = @{}

function Get-Issue([int]$Number) {
    if ($issueCache.ContainsKey($Number)) {
        return $issueCache[$Number]
    }
    $row = gh issue view $Number --repo $repo --json 'number,title,state,labels,body' | ConvertFrom-Json
    $issueCache[$Number] = $row
    return $row
}

function Get-Dependencies($body) {
    $line = ($body -split "`n" |
        Where-Object { $_ -match 'Tergantung:' } |
        Select-Object -First 1)
    if (-not $line) {
        return @()
    }
    return [regex]::Matches($line, '#(\d+)') |
        ForEach-Object { [int]$_.Groups[1].Value }
}

function Get-Stage($labels) {
    foreach ($label in $labels) {
        if ($label -match '^tahap-(\d)$') {
            return [int]$Matches[1]
        }
    }
    return 9
}

gh auth status 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw 'GitHub CLI belum login. Jalankan: gh auth login'
}

$raw = gh issue list --repo $repo --state open --label $Member --limit 50 --json 'number,title,labels,body' | ConvertFrom-Json
$issues = @()
if ($raw) {
    $issues = @($raw)
}

$ready = @()
$waiting = @()

foreach ($issue in $issues) {
    $openDependencies = @()
    foreach ($dependency in (Get-Dependencies $issue.body)) {
        $dependencyIssue = Get-Issue $dependency
        if ($dependencyIssue.state -ne 'CLOSED') {
            $openDependencies += "#$dependency"
        }
    }

    $blocked = $issue.labels.name -contains 'blocked'
    $siap = $issue.labels.name -contains 'siap'
    $row = [pscustomobject]@{
        Number = [int]$issue.number
        Title = $issue.title
        Stage = (Get-Stage $issue.labels.name)
        Issue = $issue
    }

    if ($openDependencies.Count -gt 0) {
        $row | Add-Member NoteProperty Reason ("menunggu " + ($openDependencies -join ', ')) -Force
        $waiting += $row
        continue
    }
    if ($blocked) {
        $row | Add-Member NoteProperty Reason 'label blocked belum dilepas' -Force
        $waiting += $row
        continue
    }
    if (-not $siap) {
        $row | Add-Member NoteProperty Reason 'belum ditandai siap oleh pemilik' -Force
        $waiting += $row
        continue
    }

    $ready += $row
}

$ready = $ready | Sort-Object Stage, Number

Write-Host ''
Write-Host "Brief AI untuk $display" -ForegroundColor Cyan
Write-Host ''

if ($ready.Count -eq 0) {
    Write-Host 'Belum ada tiket yang siap dikerjakan.' -ForegroundColor Yellow
    foreach ($row in ($waiting | Sort-Object Stage, Number)) {
        Write-Host "  #$($row.Number) $($row.Title): $($row.Reason)"
    }
    Write-Host ''
    Write-Host 'Jangan menulis kode. Minta pemilik menandai tiket siap setelah prasyarat selesai.' -ForegroundColor Yellow
    exit 0
}

$first = $ready | Select-Object -First 1
$slug = ($first.Title.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
$branch = "feat/$($first.Number)-$slug"
$style = switch ($Member) {
    'mahesa' { 'Gunakan bahasa sederhana. Satu langkah per pesan. Beri perintah yang bisa di-copy, lalu tunggu hasilnya.' }
    'mangde' { 'Jelaskan ringkas dan teknis. Sebut trade-off kalau ada, lalu rekomendasikan satu.' }
    default { 'Langsung ke teknis. Tunjukkan file dan perubahan yang relevan, bukan seluruh file.' }
}

$prompt = @"
Kamu AI pendamping $display di repo antrean-servis.

Sebelum coding, baca berurutan:
1. AGENTS.md
2. docs/team/START-HERE.md
3. docs/team/AI-GUIDE.md
4. $profile
5. docs/CONTRACT.md dan docs/DATA-MODEL.md kalau tiket menyentuh data

Tiket aktif: #$($first.Number) $($first.Title)
Branch: $branch

Langkah:
1. Pastikan repo sudah di main dan sudah git pull.
2. Jalankan: .\scripts\check-ticket.ps1 $($first.Number)
3. Baca body tiket di bawah dan file yang disebut di tiket.
4. Kalau hasil cek BELUM BOLEH DIMULAI, berhenti. Jangan menulis kode.
5. Kerjakan hanya tiket ini. Jangan mengubah file di luar area profil.
6. Satu tiket satu branch satu pull request. PR harus menulis: Closes #$($first.Number)
7. Jangan push langsung ke main. Tunggu label lulus sebelum tiket berikutnya.
8. Jangan commit config/supabase.json. Jangan memakai service_role di aplikasi.

$style

Setelah kode jalan: jalankan flutter analyze dan flutter test, lalu bantu buat pull request.
"@

Write-Host $prompt -ForegroundColor Yellow
Write-Host ''
Write-Host "--- Body tiket #$($first.Number) ---" -ForegroundColor DarkGray
gh issue view $first.Number --repo $repo --json body --jq .body

if ($ready.Count -gt 1) {
    Write-Host ''
    Write-Host 'Tiket siap lainnya, jangan dikerjakan bersamaan:' -ForegroundColor DarkGray
    foreach ($row in ($ready | Select-Object -Skip 1)) {
        Write-Host "  #$($row.Number) $($row.Title) (tahap $($row.Stage))"
    }
}

if ($waiting.Count -gt 0) {
    Write-Host ''
    Write-Host 'Masih menunggu, jangan dikerjakan:' -ForegroundColor DarkGray
    foreach ($row in ($waiting | Sort-Object Stage, Number)) {
        Write-Host "  #$($row.Number) $($row.Title): $($row.Reason)"
    }
}
