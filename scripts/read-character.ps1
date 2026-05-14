param(
    [Parameter(Mandatory=$true)]
    [string]$Name,
    [switch]$Identity,
    [switch]$Journal,
    [string]$Subfile
)

$baseDir = "$env:USERPROFILE\.codex\skills\character-memory\memories"
$charDir = Join-Path $baseDir $Name

if (-not (Test-Path $charDir)) {
    Write-Output "[NO_MEMORY] No memory directory found for character: $Name"
    exit 0
}

# Default: read identity + journal if no flags
$readAll = (-not $Identity -and -not $Journal -and -not $Subfile)

if ($Identity -or $readAll) {
    $identityFile = Join-Path $charDir "_identity.md"
    if (Test-Path $identityFile) {
        Write-Output "=== IDENTITY ==="
        Get-Content $identityFile -Encoding UTF8 -Raw
    }
}

if ($Journal -or $readAll) {
    $journalFile = Join-Path $charDir "_journal.md"
    if (Test-Path $journalFile) {
        Write-Output "=== JOURNAL ==="
        Get-Content $journalFile -Encoding UTF8 -Raw
    }
}

if ($Subfile) {
    $subfilePath = Join-Path $charDir "$Subfile.md"
    if (Test-Path $subfilePath) {
        Write-Output "=== SUBFILE: $Subfile ==="
        Get-Content $subfilePath -Encoding UTF8 -Raw
    } else {
        Write-Output "[NO_SUBFILE] Subfile not found: $Subfile"
    }
}