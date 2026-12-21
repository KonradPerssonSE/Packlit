# Packlit for Windows 11

The same palette as the Omarchy theme, for the parts of Windows that a theme can reach without extra software.

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`-Wallpaper 2` or `3` picks another of the plain wallpapers; `-NoApply` installs without switching.

## What it sets

- Dark mode for Windows and apps.
- Accent: brass `#b4965b`. Windows works out its own lighter and darker steps from it.
- Wallpaper: one of the three plain ones in `../backgrounds`, `#1a1408` by default.
- Windows Terminal: a color scheme named Packlit, added as a fragment so `settings.json` is not touched. Choose it once under Settings > Defaults > Appearance.

Everything is per user, nothing needs admin, and no registry keys are written by hand.

## What it doesn't

- Window borders. Windows has one accent color for title bars and borders together and no gradient, so the cyan gradient border isn't here. It takes a separate tool.
- Corners and glow: Windows 11 draws its own.
- Chrome and Edge: pick the color by hand (New tab > Customize > color picker, `#0b0a09`, from `../chromium.theme`).

## Demo

`demo.html` shows the theme on a mock Windows 11 desktop, with every color as an editable swatch. Open it in a browser and copy the two files out of it.
