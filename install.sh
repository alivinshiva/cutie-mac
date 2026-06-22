#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/alivinshiva/cutie-mac.git"

# ── Detect mode ──────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd 2>/dev/null || true)"
if [[ -f "$SCRIPT_DIR/config/yabai/yabairc" ]]; then
  DOTFILES_DIR="$SCRIPT_DIR"
else
  echo "==> Downloading cutie-mac from $REPO_URL"
  DOTFILES_DIR="$(mktemp -d)"
  git clone --depth=1 "$REPO_URL" "$DOTFILES_DIR"
fi

CUTIE_DIR="$HOME/.config/cutie-mac"
mkdir -p "$CUTIE_DIR"

echo ""
echo "  ╭──────────────────────────────╮"
echo "  │  ✨ cutie-mac installer      │"
echo "  │  keyboard-driven macOS setup │"
echo "  ╰──────────────────────────────╯"
echo ""

# ── Check macOS ──────────────────────────────────────────────────────────────
if [[ "$(uname)" != "Darwin" ]]; then
  echo "❌ cutie-mac only supports macOS."
  exit 1
fi

# ── Install Homebrew ─────────────────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
  echo "==> Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [[ -f /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
fi

# ── Helper: install cask skip if already present ─────────────────────────────
install_cask() {
  brew install --cask "$1" 2>/dev/null || echo "   ✓ $1 already installed"
}

# ── Install packages ─────────────────────────────────────────────────────────
echo "==> Installing packages..."

# Window management
brew install koekeishiya/formulae/yabai
brew install koekeishiya/formulae/skhd

# Menu bar
brew install FelixKratz/formulae/sketchybar

# Terminal
install_cask kitty kitty

# Keyboard
install_cask karabiner-elements "Karabiner-Elements"

# Launcher
install_cask raycast Raycast

# Fonts
install_cask font-fira-code-nerd-font "Font Fira Code Nerd Font"

# Dev tools
brew install git neovim ripgrep fd fzf bat eza zoxide
brew install jq yazi fastfetch

# Browser
install_cask zen-browser "Zen Browser"

echo "   Done."

# ── Fastfetch theme prompt ────────────────────────────────────────────────────
echo ""
echo "==> Choose your fastfetch theme:"
echo ""
echo "  1) Full    — detailed system info with colored sections"
echo "  2) Compact — minimal, clean, single-line entries"
echo ""
read -p "  Select theme [1/2] (default: 1): " FASTFETCH_CHOICE
FASTFETCH_CHOICE="${FASTFETCH_CHOICE:-1}"

# ── Copy configs ─────────────────────────────────────────────────────────────
echo "==> Installing configs..."

mkdir -p "$HOME/.config/yabai"
mkdir -p "$HOME/.config/skhd"
mkdir -p "$HOME/.config/sketchybar/plugins"
mkdir -p "$HOME/.config/kitty"
mkdir -p "$HOME/.config/karabiner"

cp "$DOTFILES_DIR/config/yabai/yabairc" "$HOME/.config/yabai/yabairc"
chmod +x "$HOME/.config/yabai/yabairc"

cp "$DOTFILES_DIR/config/skhd/skhdrc" "$HOME/.config/skhd/skhdrc"

cp "$DOTFILES_DIR/config/sketchybar/sketchybarrc" "$HOME/.config/sketchybar/sketchybarrc"
chmod +x "$HOME/.config/sketchybar/sketchybarrc"
cp "$DOTFILES_DIR/config/sketchybar/plugins/"*.sh "$HOME/.config/sketchybar/plugins/"
chmod +x "$HOME/.config/sketchybar/plugins/"*.sh

cp "$DOTFILES_DIR/config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"

cp "$DOTFILES_DIR/config/karabiner/karabiner.json" "$HOME/.config/karabiner/karabiner.json"

# Fastfetch config
mkdir -p "$HOME/.config/fastfetch"
case "$FASTFETCH_CHOICE" in
  2)
    cp "$DOTFILES_DIR/config/fastfetch/config-compact.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    echo "   → fastfetch: compact theme"
    ;;
  *)
    cp "$DOTFILES_DIR/config/fastfetch/config-full.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    echo "   → fastfetch: full theme"
    ;;
esac

# Copy bin scripts
mkdir -p "$HOME/.local/bin"
cp "$DOTFILES_DIR/bin/"* "$HOME/.local/bin/" 2>/dev/null || true
chmod +x "$HOME/.local/bin/"* 2>/dev/null || true

# Copy cutie-mac config reference
cp "$DOTFILES_DIR/README.md" "$CUTIE_DIR/README.md" 2>/dev/null || true

echo "   Done."

# ── Apply macOS defaults ────────────────────────────────────────────────────
echo "==> Applying macOS system preferences..."

# Keyboard
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
defaults write -g AppleKeyboardUIMode -int 3

# Trackpad
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write -g com.apple.trackpad.scaling -float 2.5

# Dock
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.4
defaults write com.apple.dock orientation -string "bottom"
defaults write com.apple.dock tilesize -int 48
defaults write com.apple.dock minimize-to-application -bool true

# Finder
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
defaults write com.apple.finder FXEnableRemoveFromICloudDriveWarning -bool false
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"

# Screenshots
defaults write com.apple.screencapture location -string "$HOME/Downloads"
defaults write com.apple.screencapture type -string "png"

# Disable DS_Store on network volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Hot corners
# Bottom right → desktop
defaults write com.apple.dock wvous-br-corner -int 4
defaults write com.apple.dock wvous-br-modifier -int 0

killall Dock Finder SystemUIServer 2>/dev/null || true
echo "   Done."

# ── Start services ──────────────────────────────────────────────────────────
echo "==> Starting services..."

# yabai
yabai --start-service 2>/dev/null || echo "   ⚠️  yabai: enable accessibility permission first"

# skhd
skhd --start-service 2>/dev/null || echo "   ⚠️  skhd: enable accessibility permission first"

# sketchybar
brew services start sketchybar 2>/dev/null || echo "   ⚠️  sketchybar service start failed"

echo "   Done."

# ── Post-install notes ──────────────────────────────────────────────────────
echo ""
echo "  ╭────────────────────────────────────────────────╮"
echo "  │  ✅ cutie-mac installed!                       │"
echo "  │                                                │"
echo "  │  Next steps:                                   │"
echo "  │  1. Open System Settings → Privacy & Security  │"
echo "  │     → Accessibility: add yabai & skhd         │"
echo "  │  2. Log out and back in (or restart)           │"
echo "  │  3. Launch Karabiner-Elements → load config    │"
echo "  │  4. Set Caps Lock → Hyper (ctrl+opt+cmd+shift) │"
echo "  │     in Karabiner-Elements                      │"
echo "  │  5. Configure Raycast:                         │"
echo "  │     - Hotkey: Hyper + Space                    │"
echo "  │     - Theme: Catppuccin Mocha                  │"
echo "  │                                                │"
echo "  │  Key bindings:                                 │"
echo "  │  Hyper + H/J/K/L  → focus window               │"
echo "  │  Hyper + 1-9      → switch space               │"
echo "  │  Hyper + Space    → float window               │"
echo "  │  Hyper + Return    → Raycast                   │"
echo "  │  Alt + Return      → kitty terminal            │"
echo "  │                                                │"
echo "  │  Docs: https://github.com/alivinshiva/cutie-mac │"
echo "  ╰────────────────────────────────────────────────╯"
echo ""
