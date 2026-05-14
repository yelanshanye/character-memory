param(
    [Parameter(Mandatory=$true)]
    [string]$Name,
    [Parameter(Mandatory=$true)]
    [string]$IdentityContent
)

$baseDir = "$env:USERPROFILE\.codex\skills\character-memory\memories"
$charDir = Join-Path $baseDir $Name
$identityFile = Join-Path $charDir "_identity.md"
$journalFile = Join-Path $charDir "_journal.md"

if (-not (Test-Path $charDir)) {
    New-Item -ItemType Directory -Path $charDir -Force | Out-Null
}

$identityContent = @"
# $Name

$IdentityContent
"@

Set-Content $identityFile -Value $identityContent -Encoding UTF8

$journalContent = @"
# $Name 对话日志

> 此文件记录每次对话。超过30天的条目会被自动压缩为摘要。

"@

Set-Content $journalFile -Value $journalContent -Encoding UTF8

Write-Output "Character initialized: $charDir"
Write-Output "  _identity.md created"
Write-Output "  _journal.md created"