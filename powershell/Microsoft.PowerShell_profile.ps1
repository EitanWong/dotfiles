# Optional Windows shell bridge for the same dotfiles repository.
$DotfilesRoot = if ($env:DOTFILES_ROOT) {
    $env:DOTFILES_ROOT
} elseif (Test-Path (Join-Path $HOME ".dotfiles")) {
    Join-Path $HOME ".dotfiles"
} else {
    Join-Path $HOME ".config"
}

$env:XDG_CONFIG_HOME = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $HOME ".config" }
$env:STARSHIP_CONFIG = Join-Path $env:XDG_CONFIG_HOME "starship.toml"
$env:GH_CONFIG_DIR = Join-Path $env:XDG_CONFIG_HOME "gh"
if ($env:TERM_PROGRAM -eq "ghostty") {
    $env:MDCAT_IMAGE_PROTOCOL = "kitty"
}

if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell | Out-String)
}

Set-Alias -Name v -Value nvim -ErrorAction SilentlyContinue
Set-Alias -Name g -Value lazygit -ErrorAction SilentlyContinue
Set-Alias -Name y -Value yazi -ErrorAction SilentlyContinue
function croot { Set-Location $DotfilesRoot }
