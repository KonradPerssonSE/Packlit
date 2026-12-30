# Packlit for Windows 11: puts back the theme you had before install.ps1 ran,
# then removes Packlit's files. Easiest: double-click revert.cmd.

param(
    # Also put back the saved registry keys (sign out and in afterwards)
    [switch]$Registry,
    # Switch back but leave the Packlit theme and terminal colors installed
    [switch]$Keep
)

$ErrorActionPreference = 'Stop'
$dataDir = Join-Path $env:LOCALAPPDATA 'Packlit'
$themesDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Themes'
$themeDir = Join-Path $themesDir 'Packlit'
$fragmentDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\Packlit'

$backup = Get-ChildItem (Join-Path $dataDir 'backup') -Directory -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending | Select-Object -First 1
if (-not $backup) {
    Write-Host 'No backup found. Pick another theme under Personalization > Themes; nothing was removed.'
    Start-Process 'ms-settings:themes'
    return
}
Write-Host "Backup:   $($backup.FullName)"

$info = Get-Content (Join-Path $backup.FullName 'backup.json') -Raw | ConvertFrom-Json
$saved = Join-Path $backup.FullName 'previous.theme'
$apply = $null

if ($info.themePath -and (Test-Path $info.themePath) -and ((Split-Path -Leaf $info.themePath) -ne 'Custom.theme')) {
    # A saved or built-in theme that is still in its place
    $apply = $info.themePath
} elseif (Test-Path $saved) {
    # An unsaved theme: Windows has overwritten it, so bring back the copy
    $lines = @(Get-Content $saved)
    if ($info.wallpaper -and (Test-Path $info.wallpaper)) {
        $lines = @($lines | ForEach-Object {
            if ($_ -match '^Wallpaper=(.*)$') {
                $old = [Environment]::ExpandEnvironmentVariables($Matches[1])
                if (-not $old -or -not (Test-Path $old) -or ((Split-Path -Leaf $old) -like 'TranscodedWallpaper*')) {
                    'Wallpaper=' + $info.wallpaper
                } else { $_ }
            } else { $_ }
        })
    }
    $apply = Join-Path $themesDir 'Before Packlit.theme'
    $lines | Set-Content -Path $apply -Encoding Unicode
}

if ($apply) {
    Write-Host "Theme:    back to $apply"
    Start-Process $apply
} else {
    Write-Host 'The saved theme file is missing. Pick a theme under Personalization > Themes.'
    Start-Process 'ms-settings:themes'
}

if ($Registry) {
    Get-ChildItem $backup.FullName -Filter '*.reg' | ForEach-Object {
        cmd /c "reg import `"$($_.FullName)`" >nul 2>&1"
    }
    Write-Host 'Registry: saved keys put back. Sign out and in for all of them to show.'
}

if (-not $Keep -and $apply) {
    Start-Sleep -Seconds 5   # let Windows finish switching before the files go
    foreach ($dir in @($themeDir, $fragmentDir)) {
        if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    }
    Write-Host 'Removed:  the Packlit theme and its terminal colors. The backup stays in place.'
}
