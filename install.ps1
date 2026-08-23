[CmdletBinding()]
param(
    [string]$ConfigHome = (Join-Path $HOME ".config")
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot ".")).Path
$BackupSuffix = ".backup.$(Get-Date -Format yyyyMMddHHmmss)"

function Backup-Path([string]$Path) {
    if (Test-Path -LiteralPath $Path) {
        $Backup = "$Path$BackupSuffix"
        Move-Item -LiteralPath $Path -Destination $Backup
        Write-Host "backup: $Backup"
    }
}

function Copy-Component([string]$Name, [string]$Destination) {
    $Source = Join-Path $RepoRoot $Name
    if (-not (Test-Path -LiteralPath $Source)) { return }
    Backup-Path $Destination
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Destination) | Out-Null
    Copy-Item -LiteralPath $Source -Destination $Destination -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $ConfigHome | Out-Null
Copy-Component "git" (Join-Path $ConfigHome "git")
Copy-Component "gh" (Join-Path $ConfigHome "gh")
Copy-Component "lazygit" (Join-Path $env:APPDATA "lazygit")
Copy-Component "nvim" (Join-Path $env:LOCALAPPDATA "nvim")
Copy-Component "yazi" (Join-Path (Join-Path $env:APPDATA "yazi") "config")
Copy-Component "ghostty" (Join-Path $env:APPDATA "ghostty")
$GhosttyLocal = Join-Path (Join-Path $env:APPDATA "ghostty") "config.local"
if (Test-Path -LiteralPath $GhosttyLocal) { Remove-Item -LiteralPath $GhosttyLocal -Force }
Copy-Component "starship.toml" (Join-Path $ConfigHome "starship.toml")

$GitIgnore = Join-Path (Join-Path $ConfigHome "git") "ignore"
git config --global core.excludesFile $GitIgnore

$ProfileTarget = $PROFILE
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $ProfileTarget) | Out-Null
if (Test-Path -LiteralPath $ProfileTarget) {
    Copy-Item -LiteralPath $ProfileTarget -Destination "$ProfileTarget$BackupSuffix"
}
Copy-Item -LiteralPath (Join-Path $RepoRoot "powershell/Microsoft.PowerShell_profile.ps1") -Destination $ProfileTarget -Force

Write-Host "installed portable config into $ConfigHome"
Write-Host "PowerShell profile: $ProfileTarget"
Write-Host "Install Ghostty, Neovim, Yazi, LazyGit, GitHub CLI, and Starship separately if needed."
