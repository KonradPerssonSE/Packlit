# Packlit for Windows 11

The same palette as the Omarchy theme, for the parts of Windows that a theme can reach without extra software.

## Install

1. Put your wallpapers in `wallpapers/` (optional).
2. Double-click `install.cmd`.

It first saves the theme you have now, then switches to Packlit. Windows opens Settings once to show the new theme.

## Go back

Double-click `revert.cmd`. It switches back to the theme you had before and removes Packlit's files. The backup stays in `%LOCALAPPDATA%\Packlit\backup`.

## What it sets

- Dark mode for Windows and apps.
- Accent: brass `#b4965b`. Windows works out its own lighter and darker steps from it.
- Wallpaper: every image in `wallpapers/`. One image is the wallpaper, several are a slideshow that changes every 30 minutes. With the folder empty you get the plain `#1a1408` from `../backgrounds`.
- Windows Terminal: a color scheme named Packlit, added as a fragment so `settings.json` is not touched. Choose it once under Settings > Defaults > Appearance.

Everything is per user and nothing needs admin.

## What the backup holds

One folder per install, in `%LOCALAPPDATA%\Packlit\backup`: a copy of your theme file, the picture that was on the desktop, and exports of the registry keys a theme touches. `revert.cmd` uses the theme file. `revert.cmd -Registry` also puts the registry keys back, as a second way if the first doesn't restore everything.

## Options

```powershell
.\install.cmd -Wallpaper Sahara     # one image from wallpapers\, by part of its name
.\install.cmd -Wallpaper 2          # a plain one: 1 = #1a1408, 2 = #0e0b07, 3 = black
.\install.cmd -SlideMinutes 10      # slideshow pace
.\install.cmd -NoApply              # install without switching
.\revert.cmd -Keep                  # switch back but leave Packlit installed
```

## Sharing it as one file

Once Packlit is applied, Windows can pack it: Settings > Personalization > Themes, right-click Packlit, Save theme for sharing. That gives a `.deskthemepack` with the wallpapers inside, which installs with a double-click on any Windows 11 machine. It carries the theme only: no terminal colors, no backup and no revert.

## What it doesn't

- Window borders. Windows has one accent color for title bars and borders together and no gradient, so the cyan gradient border isn't here. It takes a separate tool.
- Corners and glow: Windows 11 draws its own.
- Chrome and Edge: pick the color by hand (New tab > Customize > color picker, `#0b0a09`, from `../chromium.theme`).

## Demo

`demo.html` shows the theme on a mock Windows 11 desktop, with every color as an editable swatch. Open it in a browser and copy the two files out of it.
