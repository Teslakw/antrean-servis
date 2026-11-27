param(
    [Parameter(Mandatory = $true)]
    [int]$Number
)

$ErrorActionPreference = 'Stop'
$repo = 'Teslakw/antrean-servis'

$issue = gh issue view $Number --repo $repo --json 'number,title,state,labels,body' | ConvertFrom-Json

Write-Host ""
Write-Host "#$($issue.number) $($issue.title)"
Write-Host ""

if ($issue.state -ne 'OPEN') {
    Write-Host 'Tiket ini sudah ditutup.' -ForegroundColor Yellow
    exit 0
}

$dependencyLine = ($issue.body -split "`n" |
    Where-Object { $_ -match 'Tergantung:' } |
    Select-Object -First 1)

$dependencies = @()
if ($dependencyLine) {
    $dependencies = [regex]::Matches($dependencyLine, '#(\d+)') |
        ForEach-Object { [int]$_.Groups[1].Value }
}

$openDependencies = @()
foreach ($dependency in $dependencies) {
    $row = gh issue view $dependency --repo $repo --json 'number,state,title' | ConvertFrom-Json
    if ($row.state -ne 'CLOSED') {
        $openDependencies += $row
    }
}

$hasBlockedLabel = $issue.labels.name -contains 'blocked'
$hasReadyLabel = $issue.labels.name -contains 'siap'

if ($openDependencies.Count -gt 0) {
    Write-Host 'BELUM BOLEH DIMULAI' -ForegroundColor Red
    Write-Host 'Selesaikan tiket berikut lebih dulu:'
    foreach ($row in $openDependencies) {
        Write-Host "  #$($row.number) $($row.title)" -ForegroundColor Yellow
    }
    exit 1
}

if ($hasBlockedLabel) {
    Write-Host 'BELUM BOLEH DIMULAI' -ForegroundColor Red
    Write-Host 'Label blocked masih terpasang. Semua prasyarat sudah tertutup,'
    Write-Host 'jadi minta pemilik tiket melepas label blocked lebih dulu.'
    exit 1
}

if (-not $hasReadyLabel) {
    Write-Host 'BELUM BOLEH DIMULAI' -ForegroundColor Red
    Write-Host 'Label siap belum ada. Semua prasyarat sudah tertutup,'
    Write-Host 'jadi minta pemilik tiket menandai tiket siap lebih dulu.'
    exit 1
}

Write-Host 'BOLEH DIMULAI' -ForegroundColor Green

$slug = ($issue.title.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
Write-Host ''
Write-Host 'Buat branch dengan perintah ini:'
Write-Host "git checkout -b feat/$Number-$slug" -ForegroundColor Cyan
Write-Host ''
