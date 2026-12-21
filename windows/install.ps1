# Packlit for Windows 11: installs the theme (dark mode, brass accent, plain
# wallpaper) and the Windows Terminal color scheme, for the current user only.
# Run from this folder:  powershell -ExecutionPolicy Bypass -File .\install.ps1
# Undo: pick another theme in Settings > Personalization > Themes, then delete
# the two folders this script prints.

param(
    # Which of ..\backgrounds to use: 1 = #1a1408, 2 = #0e0b07, 3 = black
    [ValidateSet(1, 2, 3)][int]$Wallpaper = 1,
    # Install the files but don't switch to the theme
    [switch]$NoApply
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$backgrounds = Join-Path (Split-Path -Parent $here) 'backgrounds'

# 1. Theme and wallpapers
$themeDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Themes\Packlit'
New-Item -ItemType Directory -Force -Path $themeDir | Out-Null
Copy-Item (Join-Path $backgrounds '*.png') $themeDir -Force
$picked = Get-ChildItem $themeDir -Filter "$Wallpaper-packlit-*.png" | Select-Object -First 1
if (-not $picked) { throw "No wallpaper $Wallpaper in $backgrounds" }

$themeFile = Join-Path $themeDir 'Packlit.theme'
(Get-Content (Join-Path $here 'Packlit.theme.template')) |
    Where-Object { $_ -notmatch '^;' } |
    ForEach-Object { $_.Replace('@WALLPAPER@', $picked.FullName) } |
    Set-Content -Path $themeFile -Encoding Unicode

# 2. Windows Terminal color scheme, as a fragment (settings.json stays untouched)
$fragmentDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\Packlit'
New-Item -ItemType Directory -Force -Path $fragmentDir | Out-Null
Copy-Item (Join-Path $here 'packlit.terminal.json') (Join-Path $fragmentDir 'packlit.json') -Force

Write-Host "Theme:    $themeDir"
Write-Host "Terminal: $fragmentDir"
Write-Host 'Terminal: restart it, then Settings > Defaults > Appearance > Color scheme > Packlit.'

# 3. Switch to the theme (opens Settings once)
if (-not $NoApply) { Start-Process $themeFile }
