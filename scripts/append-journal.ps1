param(
    [Parameter(Mandatory=$true)]
    [string]$Name,
    [Parameter(Mandatory=$true)]
    [string]$Content
)

$baseDir = "$env:USERPROFILE\.codex\skills\character-memory\memories"
$charDir = Join-Path $baseDir $Name
$journalFile = Join-Path $charDir "_journal.md"

if (-not (Test-Path $charDir)) {
    Write-Output "[ERROR] Character not found: $Name. Run init-character.ps1 first."
    exit 1
}

$dateHeader = "`n## $(Get-Date -Format 'yyyy-MM-dd')`n"

Add-Content $journalFile -Value $dateHeader -Encoding UTF8
Add-Content $journalFile -Value $Content -Encoding UTF8
Add-Content $journalFile -Value "" -Encoding UTF8

Write-Output "Journal updated: $journalFile"