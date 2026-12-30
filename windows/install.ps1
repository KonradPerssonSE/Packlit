# Packlit for Windows 11: saves your current theme, then installs Packlit
# (dark mode, brass accent, wallpapers) and its Windows Terminal color scheme.
# Current user only, no admin. Easiest: double-click install.cmd.
# To go back: revert.cmd.

param(
    # One wallpaper instead of the slideshow: part of a file name in .\wallpapers,
    # or 1, 2 or 3 for the plain ones (#1a1408, #0e0b07, black)
    [string]$Wallpaper,
    # Minutes between wallpapers when there are several
    [int]$SlideMinutes = 30,
    # Install the files but don't switch to the theme
    [switch]$NoApply
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$dataDir = Join-Path $env:LOCALAPPDATA 'Packlit'
$themeDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Themes\Packlit'
$themeFile = Join-Path $themeDir 'Packlit.theme'
$fragmentDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\Packlit'

# 1. Save what is there now, unless Packlit is already the current theme
$themesKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes'
$current = (Get-ItemProperty $themesKey -ErrorAction SilentlyContinue).CurrentTheme
if ($current -and ($current -eq $themeFile)) {
    Write-Host 'Packlit is already your theme, so no new backup was made.'
} else {
    $backup = Join-Path $dataDir ('backup\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
    New-Item -ItemType Directory -Force -Path $backup | Out-Null

    if ($current -and (Test-Path $current)) { Copy-Item $current (Join-Path $backup 'previous.theme') -Force }

    # The picture on the desktop right now, in case the old theme points at a file that gets replaced
    $shown = (Get-ItemProperty 'HKCU:\Control Panel\Desktop' -ErrorAction SilentlyContinue).WallPaper
    if (-not $shown -or -not (Test-Path $shown)) { $shown = Join-Path $env:APPDATA 'Microsoft\Windows\Themes\TranscodedWallpaper' }
    $savedWallpaper = $null
    if (Test-Path $shown) {
        $ext = [IO.Path]::GetExtension($shown); if (-not $ext) { $ext = '.jpg' }
        $savedWallpaper = Join-Path $backup ('wallpaper' + $ext)
        Copy-Item $shown $savedWallpaper -Force
    }

    # Registry copies as a second safety net (revert.cmd -Registry puts them back)
    $keys = [ordered]@{
        'desktop'     = 'HKCU\Control Panel\Desktop'
        'colors'      = 'HKCU\Control Panel\Colors'
        'themes'      = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes'
        'dwm'         = 'HKCU\Software\Microsoft\Windows\DWM'
        'accent'      = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent'
        'wallpapers'  = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Wallpapers'
    }
    foreach ($name in $keys.Keys) {
        $file = Join-Path $backup ($name + '.reg')
        cmd /c "reg export `"$($keys[$name])`" `"$file`" /y >nul 2>&1"
    }

    [ordered]@{ created = (Get-Date -Format 's'); themePath = $current; wallpaper = $savedWallpaper } |
        ConvertTo-Json | Set-Content -Path (Join-Path $backup 'backup.json') -Encoding UTF8
    Write-Host "Backup:   $backup"
}

# 2. Wallpapers: your own from .\wallpapers, else the plain ones
$plainDir = @((Join-Path $here 'backgrounds'), (Join-Path (Split-Path -Parent $here) 'backgrounds')) |
    Where-Object { Test-Path $_ } | Select-Object -First 1
$plain = @()
if ($plainDir) { $plain = @(Get-ChildItem $plainDir -Filter '*.png' | Sort-Object Name) }
$own = @(Get-ChildItem (Join-Path $here 'wallpapers') -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension -match '^\.(jpe?g|png|bmp)$' } | Sort-Object Name)

if ($Wallpaper -match '^[123]$') {
    $chosen = @($plain[[int]$Wallpaper - 1])
} elseif ($Wallpaper) {
    $chosen = @($own | Where-Object { $_.Name -like "*$Wallpaper*" } | Select-Object -First 1)
} elseif ($own.Count -gt 0) {
    $chosen = $own
} else {
    $chosen = @($plain | Select-Object -First 1)
}
$chosen = @($chosen | Where-Object { $_ })
if ($chosen.Count -eq 0) { throw "No wallpaper found. Put images in $here\wallpapers, or check the name you gave." }

$imageDir = Join-Path $themeDir 'DesktopBackground'
if (Test-Path $imageDir) { Remove-Item $imageDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $imageDir | Out-Null
$images = @($chosen | ForEach-Object { Copy-Item $_.FullName $imageDir -Force; Join-Path $imageDir $_.Name })

# 3. The theme file
$lines = @(Get-Content (Join-Path $here 'Packlit.theme.template') |
    Where-Object { $_ -notmatch '^;' } |
    ForEach-Object { $_.Replace('@WALLPAPER@', $images[0]) })
if ($images.Count -gt 1) {
    $lines += ''
    $lines += '[Slideshow]'
    $lines += 'Interval=' + ([Math]::Max(1, $SlideMinutes) * 60000)
    $lines += 'Shuffle=0'
    $lines += 'ImagesRootPath=' + $imageDir
    for ($i = 0; $i -lt $images.Count; $i++) { $lines += "Item${i}Path=" + $images[$i] }
}
$lines | Set-Content -Path $themeFile -Encoding Unicode

# 4. Windows Terminal color scheme, as a fragment (settings.json stays untouched)
New-Item -ItemType Directory -Force -Path $fragmentDir | Out-Null
Copy-Item (Join-Path $here 'packlit.terminal.json') (Join-Path $fragmentDir 'packlit.json') -Force

Write-Host "Theme:    $themeDir ($($images.Count) wallpaper(s))"
Write-Host "Terminal: $fragmentDir"
Write-Host 'Terminal: restart it, then Settings > Defaults > Appearance > Color scheme > Packlit.'
Write-Host 'To go back to what you had: revert.cmd'

# 5. Switch to the theme (Windows opens Settings once)
if (-not $NoApply) { Start-Process $themeFile }
