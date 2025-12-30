# ===============================
# Flatten Organizer (Opposite of A-Z sort)
# Moves files from #, A-Z (and optionally subfolders) back into the root folder
# Collision-safe (adds (1), (2), etc.)
# Stays open when done
# ===============================

$Root = Get-Location

function Get-UniquePath {
    param(
        [Parameter(Mandatory=$true)][string]$DestFolder,
        [Parameter(Mandatory=$true)][string]$FileName
    )
    $base = [System.IO.Path]::GetFileNameWithoutExtension($FileName)
    $ext  = [System.IO.Path]::GetExtension($FileName)

    $candidate = Join-Path $DestFolder $FileName
    if (-not (Test-Path -LiteralPath $candidate)) { return $candidate }

    $i = 1
    while ($true) {
        $newName = "{0} ({1}){2}" -f $base, $i, $ext
        $candidate = Join-Path $DestFolder $newName
        if (-not (Test-Path -LiteralPath $candidate)) { return $candidate }
        $i++
    }
}

Write-Host "Root folder: $Root"
Write-Host "Flattening files back into root..." -ForegroundColor Cyan

# Build the list of source folders: # plus A-Z
$sourceFolders = @()

$hash = Join-Path $Root "#"
if (Test-Path -LiteralPath $hash) { $sourceFolders += $hash }

foreach ($code in 65..90) {
    $letter = [char]$code
    $p = Join-Path $Root $letter
    if (Test-Path -LiteralPath $p) { $sourceFolders += $p }
}

if ($sourceFolders.Count -eq 0) {
    Write-Host "No # or A-Z folders found in root. Nothing to flatten." -ForegroundColor Yellow
} else {

    foreach ($folder in $sourceFolders) {
        Write-Host "`nScanning: $folder" -ForegroundColor DarkCyan

        # -Recurse pulls from subfolders too. Remove -Recurse if you only want top-level.
        Get-ChildItem -LiteralPath $folder -Force -Recurse | Where-Object { -not $_.PSIsContainer } | ForEach-Object {

            # Optional: skip scripts so you don't move your tools around
            if ($_.Extension -eq ".ps1") { return }

            $dest = Get-UniquePath -DestFolder $Root -FileName $_.Name
            if ($dest -ne (Join-Path $Root $_.Name)) {
                Write-Host "Duplicate in root, renaming: '$($_.Name)' -> '$(Split-Path $dest -Leaf)'" -ForegroundColor Magenta
            } else {
                Write-Host "Moving '$($_.Name)' -> root" -ForegroundColor Yellow
            }

            Move-Item -LiteralPath $_.FullName -Destination $dest
        }
    }
}

Write-Host "`nDone." -ForegroundColor Green
Write-Host "`nPress any key to close this window..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
