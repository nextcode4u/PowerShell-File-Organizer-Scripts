# PowerShell File Organizer Scripts

A small set of PowerShell scripts to organize files alphabetically and flatten folders back to a single directory.

## Scripts Included

### Alphabetic organizer.ps1
- Organizes files in the current directory into folders:
  - `#` for files starting with numbers or symbols
  - `A` – `Z` for files starting with letters
- Automatically creates the folders if they don’t exist
- Leaves the PowerShell window open when finished

### Flatten back to root.ps1
- Moves all files from subfolders back into the root directory
- Deletes empty folders after files are moved
- Useful for undoing the alphabetical organization

## Requirements
- Windows
- PowerShell 5.1 or newer  
  (Works with Windows PowerShell and PowerShell 7+)

## How to Use

1. Place the script in the folder you want to organize
2. Right-click the `.ps1` file → **Run with PowerShell**

If scripts are blocked, run this once in PowerShell:
```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
