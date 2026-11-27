param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('mangde', 'mahesa', 'owner')]
    [string]$Member
)

$ErrorActionPreference = 'Stop'
$repo = 'Teslakw/antrean-servis'
$issueCache = @{}

function Get-Issue([int]$Number) {
    if ($issueCache.ContainsKey($Number)) {
        return $issueCache[$Number]
    }
    $row = gh issue view $Number --repo $repo --json 'number,title,state,labels,body' | ConvertFrom-Json
    $issueCache[$Number] = $row
    return $row
}

function Get-Dependencies($Issue) {
    $line = ($Issue.body -split "`n" |
        Where-Object { $_ -match 'Tergantung:' } |
        Select-Object -First 1)
    if (-not $line) {
        return @()
    }
    return [regex]::Matches($line, '#(\d+)') |
        ForEach-Object { [int]$_.Groups[1].Value }
}

$issuesRaw = gh issue list --repo $repo --state open --label $Member --json 'number,title,labels,body' --limit 50 | ConvertFrom-Json
$issues = @()
if ($issuesRaw) {
    $issues = @($issuesRaw)
}

Write-Host ''
Write-Host "Tiket untuk $Member" -ForegroundColor Cyan
Write-Host ''

if ($issues.Count -eq 0) {
    Write-Host 'Tidak ada tiket terbuka dengan label ini.' -ForegroundColor Yellow
    exit 0
}

$prsRaw = gh pr list --repo $repo --state open --json 'number,title,body,labels' | ConvertFrom-Json
$prs = @()
if ($prsRaw) {
    $prs = @($prsRaw)
}
foreach ($pr in $prs) {
    $match = [regex]::Match($pr.body, '(?i)(?:closes|fixes|resolves)\s+#(\d+)')
    if (-not $match.Success) {
        continue
    }
    $linked = Get-Issue ([int]$match.Groups[1].Value)
    if ($linked.labels.name -contains $Member) {
        Write-Host "Selesaikan dulu PR #$($pr.number): $($pr.title)" -ForegroundColor Yellow
        Write-Host 'Jangan mulai tiket berikutnya sebelum PR ini lulus review gate dan di-merge.'
        exit 0
    }
}

$ready = @()
$waiting = @()

$ordered = @()
foreach ($issue in $issues) {
    $stage = 9
    foreach ($label in $issue.labels.name) {
        if ($label -match '^tahap-(\d)$') {
            $stage = [int]$Matches[1]
            break
        }
    }
    $ordered += [pscustomobject]@{
        Issue = $issue
        Stage = $stage
        Number = [int]$issue.number
    }
}
$ordered = $ordered | Sort-Object Stage, Number

foreach ($row in $ordered) {
    $issue = $row.Issue
    $openDependencies = @()
    foreach ($dependency in (Get-Dependencies $issue)) {
        $dependencyIssue = Get-Issue $dependency
        if ($dependencyIssue.state -ne 'CLOSED') {
            $openDependencies += "#$dependency"
        }
    }

    $hasBlockedLabel = $issue.labels.name -contains 'blocked'

    if ($openDependencies.Count -gt 0) {
        $waiting += [pscustomobject]@{
            Number = $issue.number
            Title = $issue.title
            Reason = "menunggu $($openDependencies -join ', ')"
        }
        continue
    }

    if ($hasBlockedLabel) {
        $waiting += [pscustomobject]@{
            Number = $issue.number
            Title = $issue.title
            Reason = 'label blocked belum dilepas, minta pemilik tiket'
        }
        continue
    }

    if (-not ($issue.labels.name -contains 'siap')) {
        $waiting += [pscustomobject]@{
            Number = $issue.number
            Title = $issue.title
            Reason = 'belum ditandai siap oleh pemilik'
        }
        continue
    }

    $ready += $row
}

if ($ready.Count -eq 0) {
    Write-Host 'Belum ada tiket yang bisa dimulai.' -ForegroundColor Yellow
    foreach ($row in $waiting) {
        Write-Host "  #$($row.Number) $($row.Title): $($row.Reason)"
    }
    exit 0
}

Write-Host 'Tiket yang siap dikerjakan:' -ForegroundColor Green
foreach ($item in $ready) {
    Write-Host "  #$($item.Issue.number) $($item.Issue.title) (tahap $($item.Stage))"
}

$first = ($ready | Select-Object -First 1).Issue
$slug = ($first.title.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
Write-Host ''
Write-Host 'Mulai dari yang ini:' -ForegroundColor Green
Write-Host "  #$($first.number) $($first.title)"
Write-Host ''
Write-Host 'Cek dulu dengan:' -ForegroundColor Cyan
Write-Host "  .\scripts\check-ticket.ps1 $($first.number)"
Write-Host ''
Write-Host 'Lalu buat branch:' -ForegroundColor Cyan
Write-Host "  git checkout -b feat/$($first.number)-$slug"
Write-Host ''
