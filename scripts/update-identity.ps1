param(
    [Parameter(Mandatory=$true)]
    [string]$Name,
    [Parameter(Mandatory=$true)]
    [string]$Content
)

$baseDir = "$env:USERPROFILE\.codex\skills\character-memory\memories"
$charDir = Join-Path $baseDir $Name
$identityFile = Join-Path $charDir "_identity.md"

if (-not (Test-Path $charDir)) {
    Write-Output "[ERROR] Character not found: $Name. Run init-character.ps1 first."
    exit 1
}

$fullContent = @"
# $Name

$Content
"@

Set-Content $identityFile -Value $fullContent -Encoding UTF8

Write-Output "Identity updated: $identityFile"