param(
    [Parameter(Mandatory=$true)]
    [string]$Name,
    [int]$DaysThreshold = 30
)

$baseDir = "$env:USERPROFILE\.codex\skills\character-memory\memories"
$charDir = Join-Path $baseDir $Name
$journalFile = Join-Path $charDir "_journal.md"

if (-not (Test-Path $journalFile)) {
    Write-Output "[ERROR] Journal not found for character: $Name"
    exit 1
}

$content = Get-Content $journalFile -Encoding UTF8 -Raw

$lines = $content -split "`n"
$header = @()
$entries = @()
$currentEntry = @()
$inHeader = $true
$cutoffDate = (Get-Date).AddDays(-$DaysThreshold)

foreach ($line in $lines) {
    if ($inHeader) {
        if ($line -match "^## \d{4}-\d{2}-\d{2}") {
            $inHeader = $false
            $currentEntry = @($line)
        } else {
            $header += $line
        }
    } else {
        if ($line -match "^## \d{4}-\d{2}-\d{2}") {
            if ($currentEntry.Count -gt 0) {
                $entries += ,($currentEntry -join "`n")
            }
            $currentEntry = @($line)
        } else {
            $currentEntry += $line
        }
    }
}
if ($currentEntry.Count -gt 0) {
    $entries += ,($currentEntry -join "`n")
}

$recentEntries = @()
$oldEntriesByMonth = @{}

foreach ($entry in $entries) {
    if ($entry -match "^## (\d{4}-\d{2})-\d{2}") {
        $entryDate = [DateTime]::ParseExact($Matches[1] + "-01", "yyyy-MM-dd", $null)
        if ($entryDate -lt $cutoffDate) {
            $monthKey = $Matches[1]
            if (-not $oldEntriesByMonth.ContainsKey($monthKey)) {
                $oldEntriesByMonth[$monthKey] = @()
            }
            $oldEntriesByMonth[$monthKey] += $entry
        } else {
            $recentEntries += $entry
        }
    } else {
        $recentEntries += $entry
    }
}

$output = ($header -join "`n").TrimEnd()

foreach ($month in ($oldEntriesByMonth.Keys | Sort-Object)) {
    $monthEntries = $oldEntriesByMonth[$month]
    $entryCount = $monthEntries.Count
    
    $allText = $monthEntries -join " "
    $subfileRefs = @()
    $refMatches = [regex]::Matches($allText, "\[([^\]]+\.md)\]")
    foreach ($m in $refMatches) {
        $ref = $m.Groups[1].Value
        if ($ref -notin $subfileRefs) {
            $subfileRefs += $ref
        }
    }
    
    $keyLines = @()
    foreach ($entry in $monthEntries) {
        $entryLines = $entry -split "`n" | Where-Object { 
            $_ -notmatch "^## \d{4}" -and 
            $_ -notmatch "^>.*" -and 
            $_ -notmatch "^\s*$" -and
            $_.Length -gt 10
        } | Select-Object -First 3
        $keyLines += $entryLines
    }
    
    $summary = ($keyLines | Select-Object -First 5) -join "; "
    if ($summary.Length -gt 200) {
        $summary = $summary.Substring(0, 200) + "..."
    }
    
    $output += "`n`n## $month summary"
    $output += "`n`n> $entryCount conversations. $summary"
    if ($subfileRefs.Count -gt 0) {
        $refList = ($subfileRefs | ForEach-Object { "[$_]($_)" }) -join ", "
        $output += "`n> See: $refList"
    }
}

if ($recentEntries.Count -gt 0) {
    $output += "`n"
    $output += ($recentEntries -join "`n")
}

Set-Content $journalFile -Value $output -Encoding UTF8

$oldCount = ($oldEntriesByMonth.Values | ForEach-Object { $_.Count } | Measure-Object -Sum).Sum
Write-Output "Journal compressed: $journalFile"
Write-Output "  Old entries compressed: $oldCount"
Write-Output "  Recent entries kept: $($recentEntries.Count)"