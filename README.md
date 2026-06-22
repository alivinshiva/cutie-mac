# cutie-mac

> A keyboard-driven, Catppuccin-themed macOS desktop for developers.

Inspired by [Omakub](https://github.com/basecamp/omakub), cutie-mac transforms macOS into a keyboard-first development environment with a single command.

## Features

| Component | What it does |
|---|---|
| **yabai** + **skhd** | Tiling window manager + keyboard-driven window controls |
| **SketchyBar** | Custom menu bar with spaces, clock, battery, volume |
| **kitty** | GPU-accelerated terminal with Catppuccin theme |
| **Karabiner-Elements** | Hyper key + custom key mappings |
| **Raycast** | Spotlight replacement with clipboard manager |
| **Catppuccin Mocha** | Consistent color scheme everywhere |
| **macOS defaults** | Sensible system preference tweaks |

## Key Bindings

| Shortcut | Action |
|---|---|
| `Hyper + H/J/K/L` | Focus window left/down/up/right |
| `Shift + Hyper + H/J/K/L` | Move window |
| `Hyper + 1-9` | Switch space |
| `Shift + Hyper + 1-9` | Move window to space |
| `Hyper + Space` | Toggle float window |
| `Hyper + F` | Toggle fullscreen |
| `Hyper + Return` | Open Raycast |
| `Alt + Return` | Open kitty |
| `Hyper + C` | Open VS Code |
| `Hyper + B` | Open Zen Browser |

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/alivinshiva/cutie-mac/master/install.sh)"
```

Or locally:

```bash
git clone https://github.com/alivinshiva/cutie-mac.git ~/.config/cutie-mac
cd ~/.config/cutie-mac && ./install.sh
```

## After Install

1. **System Settings → Privacy & Security → Accessibility**
   - Add `yabai` and `skhd`

2. **Karabiner-Elements**
   - Launch it → your config is loaded automatically
   - Set Caps Lock to Hyper (or your preference)

3. **Raycast**
   - Set hotkey: `Hyper + Space`
   - Install Catppuccin theme from Raycast store

4. **Restart** or log out and back in

## Updating

```bash
cutie-update
```

## Included Packages

- `yabai` + `skhd` — tiling WM & hotkey daemon
- `sketchybar` — menu bar replacement
- `kitty` — terminal emulator
- `karabiner-elements` — keyboard customizer
- `raycast` — launcher
- `neovim` `ripgrep` `fd` `fzf` `bat` `eza` `zoxide` — dev essentials
- `zen-browser` — privacy-first browser
- `yazi` — terminal file manager
- `Fira Code Nerd Font` — monospace font

## Color Palette

cutie-mac uses **Catppuccin Mocha** by default.

| Color | Hex | Usage |
|---|---|---|
| Base | `#1e1e2e` | Background |
| Surface0 | `#313244` | Cards, inputs |
| Surface1 | `#45475a` | Borders, hover |
| Text | `#cdd6f4` | Foreground |
| Lavender | `#b4befe` | Accent, focus |
| Blue | `#89b4fa` | Secondary accent |
| Green | `#a6e3a1` | Success, battery |
| Yellow | `#f9e2af` | Clock |
| Red | `#f38ba8` | Alerts |

## Related

- [cutie-code](https://github.com/alivinshiva/cutie-code) — Catppuccin VS Code config

## License

MIT
