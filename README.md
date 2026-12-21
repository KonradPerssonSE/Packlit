# Packlit

An Omarchy theme: warm near-black with parchment-colored text and clean, classic terminal colors, with a brass accent (folders in Files) and cyan window borders. The name joins two design languages, Parchment & Plex and Backlit.

## Install

```bash
omarchy theme install https://github.com/KonradPerssonSE/Packlit
```

Then pick Packlit in the theme switcher, or run `omarchy theme set packlit`.

## What's in it

- `colors.toml`: the palette. Omarchy generates every app's colors from it, including the window borders (`hyprland_active_border`, `hyprland_inactive_border`).
- `backgrounds/`: three plain wallpapers, `#1a1408` (the selection color), `#0e0b07` (lighter background) and black.
- `hyprland.lua`: 2px window corners and a faint glow on the focused window. When you install a theme from git, Omarchy drops every `.lua` file from it, so you get Omarchy's default corners and no glow. To get them anyway, copy this file into `~/.config/omarchy/themes/packlit/` yourself.
- `chromium.theme`: the seed color (`r,g,b`) for Chrome, Chromium, Edge and Brave. Chrome uses it exactly for the tab strip and works out a lighter toolbar from it. A barely warm near-black gives a warm grey toolbar (`#3e3832`). With the background color as seed, the toolbar comes out brown.

## Editing

`editor/index.html` is a visual editor for the theme: every color with contrast checks, the borders, corners, glow and Chrome seed, on a mock desktop. Open it in a browser and copy out `colors.toml`, `hyprland.lua` and `chromium.theme`.

## Windows 11

`windows/` holds the same palette for Windows 11: dark mode, brass accent, plain wallpaper and a Windows Terminal color scheme. See [windows/README.md](windows/README.md).
