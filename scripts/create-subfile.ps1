param(
    [Parameter(Mandatory=$true)]
    [string]$Name,
    [Parameter(Mandatory=$true)]
    [string]$SubfileName,
    [Parameter(Mandatory=$true)]
    [string]$Content
)

$baseDir = "$env:USERPROFILE\.codex\skills\character-memory\memories"
$charDir = Join-Path $baseDir $Name
$subfilePath = Join-Path $charDir "$SubfileName.md"
$journalFile = Join-Path $charDir "_journal.md"

if (-not (Test-Path $charDir)) {
    Write-Output "[ERROR] Character not found: $Name. Run init-character.ps1 first."
    exit 1
}

# Create subfile
Set-Content $subfilePath -Value $Content -Encoding UTF8

# Add reference link to journal
$refEntry = "`n> 📎 话题分裂 → 详见 [$SubfileName.md]($SubfileName.md)`n"
Add-Content $journalFile -Value $refEntry -Encoding UTF8

Write-Output "Subfile created: $subfilePath"
Write-Output "Reference added to journal"