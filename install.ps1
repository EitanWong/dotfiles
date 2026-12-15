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
    if ([System.IO.Path]::GetFullPath($Source) -ieq [System.IO.Path]::GetFullPath($Destination)) { return }
    Backup-Path $Destination
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Destination) | Out-Null
    Copy-Item -LiteralPath $Source -Destination $Destination -Recurse -Force
}

function Install-MarkdownTools {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw "WinGet is required to install Glow and Rust. Install App Installer, then rerun this script."
    }

    if (-not (Get-Command glow -ErrorAction SilentlyContinue)) {
        winget install --id charmbracelet.glow --exact --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) { throw "WinGet failed to install Glow (exit $LASTEXITCODE)." }
    }
    $WingetLinks = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links"
    $env:PATH = "$WingetLinks;$env:PATH"

    if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
        winget install --id Rustlang.Rustup --exact --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) { throw "WinGet failed to install Rustup (exit $LASTEXITCODE)." }
        $env:PATH = "$env:USERPROFILE\.cargo\bin;$env:PATH"
    }

    $CargoBin = Join-Path $env:USERPROFILE ".cargo\bin"
    if (Test-Path -LiteralPath $CargoBin) { $env:PATH = "$CargoBin;$env:PATH" }

    if (-not (Get-Command mdcat -ErrorAction SilentlyContinue)) {
        cargo install mdcat --locked
        if ($LASTEXITCODE -ne 0) { throw "Cargo failed to install mdcat (exit $LASTEXITCODE)." }
        $env:PATH = "$CargoBin;$env:PATH"
    }

    foreach ($Tool in @("glow", "mdcat")) {
        if (-not (Get-Command $Tool -ErrorAction SilentlyContinue)) {
            throw "$Tool is not on PATH after installation. Open a new terminal and rerun this script."
        }
    }
    glow --version | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Glow failed its version check." }
    mdcat --version | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "mdcat failed its version check." }
}

New-Item -ItemType Directory -Force -Path $ConfigHome | Out-Null
Copy-Component "git" (Join-Path $ConfigHome "git")
Copy-Component "gh" (Join-Path $ConfigHome "gh")
Copy-Component "lazygit" (Join-Path $env:APPDATA "lazygit")
Copy-Component "nvim" (Join-Path $env:LOCALAPPDATA "nvim")
Copy-Component "yazi" (Join-Path (Join-Path $env:APPDATA "yazi") "config")
Copy-Component "ghostty" (Join-Path $env:APPDATA "ghostty")
Copy-Component "starship.toml" (Join-Path $ConfigHome "starship.toml")

Install-MarkdownTools

if (Get-Command ya -ErrorAction SilentlyContinue) {
    ya pkg install
    if ($LASTEXITCODE -ne 0) { Write-Warning "Yazi package download failed; local Markdown preview remains available." }
    ya --version | Out-Null
}

if (Get-Command nvim -ErrorAction SilentlyContinue) {
    nvim --headless "+Lazy! install" "+qa"
    if ($LASTEXITCODE -ne 0) { throw "Neovim plugin installation failed (exit $LASTEXITCODE)." }
    nvim --headless "+setfiletype markdown" '+lua assert(vim.fn.exists(":MdRender") == 2, "md-render.nvim did not register :MdRender")' "+qa"
    if ($LASTEXITCODE -ne 0) { throw "Neovim Markdown preview validation failed (exit $LASTEXITCODE)." }
}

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
