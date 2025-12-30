# ===============================
# Alphabetical File Organizer (A-Z folders, # folder, collision-safe)
# Works even on older PowerShell builds
# ===============================

$TargetPath = Get-Location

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

function Ensure-Folder {
    param(
        [Parameter(Mandatory=$true)][string]$FolderPath,
        [Parameter(Mandatory=$true)][string]$HashFolderPath
    )

    if (Test-Path -LiteralPath $FolderPath) {
        $item = Get-Item -LiteralPath $FolderPath -Force
        if (-not $item.PSIsContainer) {
            Write-Host "Conflict: '$($item.Name)' is a FILE, moving into '#'" -ForegroundColor Red
            $dest = Get-UniquePath -DestFolder $HashFolderPath -FileName $item.Name
            Move-Item -LiteralPath $item.FullName -Destination $dest
            Remove-Item -LiteralPath $FolderPath -Force -ErrorAction SilentlyContinue
        }
    }

    if (-not (Test-Path -LiteralPath $FolderPath)) {
        New-Item -ItemType Directory -Path $FolderPath -Force | Out-Null
        Write-Host "Ensured folder: $(Split-Path $FolderPath -Leaf)" -ForegroundColor Green
    }
}

Write-Host "Target folder: $TargetPath"
Write-Host "Creating/ensuring alphabet folders..." -ForegroundColor Cyan

# Ensure # folder first
$hashFolder = Join-Path $TargetPath "#"
Ensure-Folder -FolderPath $hashFolder -HashFolderPath $hashFolder

# Create A-Z letters explicitly from ASCII codes (65..90)
foreach ($code in 65..90) {
    $letter = [char]$code
    $folderPath = Join-Path $TargetPath $letter
    Ensure-Folder -FolderPath $folderPath -HashFolderPath $hashFolder
}

Write-Host "Organizing files..." -ForegroundColor Cyan

# Move files (not folders) into # or A-Z
Get-ChildItem -LiteralPath $TargetPath -Force | Where-Object { -not $_.PSIsContainer } | ForEach-Object {

    # Optional: skip the script itself
    if ($_.Extension -eq ".ps1") { return }

    $firstChar = $_.Name.Substring(0,1).ToUpperInvariant()

    if ($firstChar -match '^[A-Z]$') {
        $destFolder = Join-Path $TargetPath $firstChar
    } else {
        $destFolder = $hashFolder
    }

    $finalDestPath = Get-UniquePath -DestFolder $destFolder -FileName $_.Name
    Write-Host "Moving '$($_.Name)' -> '$(Split-Path $destFolder -Leaf)\'" -ForegroundColor Yellow
    Move-Item -LiteralPath $_.FullName -Destination $finalDestPath
}

Write-Host "`nDone." -ForegroundColor Green
Write-Host "`nPress any key to close this window..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
