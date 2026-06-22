#!/usr/bin/env bash
set -euo pipefail

echo ""
echo "  ╭──────────────────────────────╮"
echo "  │  🗑️  cutie-mac uninstaller   │"
echo "  ╰──────────────────────────────╯"
echo ""

# ── Confirm ──────────────────────────────────────────────────────────────────
read -p "This will remove cutie-mac configs, apps, and revert system settings. Continue? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo "Cancelled."
  exit 0
fi

# ── Stop services ────────────────────────────────────────────────────────────
echo "==> Stopping services..."

yabai --stop-service 2>/dev/null && yabai --uninstall-service 2>/dev/null && echo "   ✓ yabai stopped" || echo "   - yabai not running"
skhd --stop-service 2>/dev/null && skhd --uninstall-service 2>/dev/null && echo "   ✓ skhd stopped" || echo "   - skhd not running"
brew services stop sketchybar 2>/dev/null && echo "   ✓ sketchybar stopped" || echo "   - sketchybar not running"

# ── Remove config files ──────────────────────────────────────────────────────
echo "==> Removing config files..."

rm -rf "$HOME/.config/yabai"
rm -rf "$HOME/.config/skhd"
rm -rf "$HOME/.config/sketchybar"
rm -rf "$HOME/.config/kitty"
rm -rf "$HOME/.config/karabiner"
rm -rf "$HOME/.config/cutie-mac"
rm -f "$HOME/.local/bin/cutie-update"
rm -f "$HOME/.local/bin/cutie-screenshot"
rm -f "$HOME/.local/bin/cutie-theme"
rm -f "$HOME/.local/bin/cutie-status"

echo "   Done."

# ── Uninstall packages (keep dev tools) ──────────────────────────────────────
echo "==> Uninstalling cutie-mac apps..."

brew uninstall koekeishiya/formulae/yabai 2>/dev/null && echo "   ✓ yabai removed" || echo "   - yabai not installed"
brew uninstall koekeishiya/formulae/skhd 2>/dev/null && echo "   ✓ skhd removed" || echo "   - skhd not installed"
brew uninstall FelixKratz/formulae/sketchybar 2>/dev/null && echo "   ✓ sketchybar removed" || echo "   - sketchybar not installed"
brew uninstall --cask kitty 2>/dev/null && echo "   ✓ kitty removed" || echo "   - kitty not installed"
brew uninstall --cask karabiner-elements 2>/dev/null && echo "   ✓ karabiner-elements removed" || echo "   - karabiner-elements not installed"
brew uninstall --cask raycast 2>/dev/null && echo "   ✓ raycast removed" || echo "   - raycast not installed"
brew uninstall --cask zen-browser 2>/dev/null && echo "   ✓ zen browser removed" || echo "   - zen browser not installed"

# Font can stay, it's harmless
brew uninstall --cask font-fira-code-nerd-font 2>/dev/null && echo "   ✓ Fira Code Nerd Font removed" || echo "   - font not installed"

echo "   Done."

# ── Remove leftover taps ─────────────────────────────────────────────────────
echo "==> Cleaning up Homebrew taps..."
brew untap koekeishiya/formulae 2>/dev/null || true
brew untap FelixKratz/formulae 2>/dev/null || true
echo "   Done."

# ── Clean caches and leftover files ──────────────────────────────────────────
echo "==> Cleaning caches and temp files..."

# Brew cache
brew cleanup --prune=all 2>/dev/null || true

# yabai scripting addition (installed in /Library)
sudo rm -rf "/Library/Application Support/org.nixos.yabai" 2>/dev/null || true

# LaunchAgents
rm -f "$HOME/Library/LaunchAgents/com.koekeishiya.yabai.plist" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/com.koekeishiya.skhd.plist" 2>/dev/null || true

# Sketchybar SbarLua
rm -rf "$HOME/.local/share/sketchybar" 2>/dev/null || true

# kitty cache
rm -rf "$HOME/Library/Caches/kitty" 2>/dev/null || true

# karabiner cache
rm -rf "$HOME/Library/Application Support/Karabiner-Elements" 2>/dev/null || true

# Remove any stray temp dirs from curl install
rm -rf /tmp/tmp.*cutie* /tmp/cutie-mac 2>/dev/null || true

echo "   Done."

# ── Revert macOS defaults ────────────────────────────────────────────────────
echo "==> Reverting macOS system preferences..."

# Keyboard
defaults delete -g KeyRepeat 2>/dev/null || true
defaults delete -g InitialKeyRepeat 2>/dev/null || true
defaults delete -g AppleKeyboardUIMode 2>/dev/null || true

# Trackpad
defaults delete com.apple.AppleMultitouchTrackpad Clicking 2>/dev/null || true
defaults delete -g com.apple.trackpad.scaling 2>/dev/null || true

# Dock
defaults delete com.apple.dock autohide 2>/dev/null || true
defaults delete com.apple.dock autohide-delay 2>/dev/null || true
defaults delete com.apple.dock autohide-time-modifier 2>/dev/null || true
defaults delete com.apple.dock orientation 2>/dev/null || true
defaults delete com.apple.dock tilesize 2>/dev/null || true
defaults delete com.apple.dock minimize-to-application 2>/dev/null || true
defaults delete com.apple.dock wvous-br-corner 2>/dev/null || true
defaults delete com.apple.dock wvous-br-modifier 2>/dev/null || true

# Finder
defaults delete com.apple.finder ShowPathbar 2>/dev/null || true
defaults delete com.apple.finder ShowStatusBar 2>/dev/null || true
defaults delete NSGlobalDomain AppleShowAllExtensions 2>/dev/null || true
defaults delete com.apple.finder FXDefaultSearchScope 2>/dev/null || true
defaults delete com.apple.finder FXEnableRemoveFromICloudDriveWarning 2>/dev/null || true
defaults delete com.apple.finder _FXSortFoldersFirst 2>/dev/null || true
defaults delete com.apple.finder FXPreferredViewStyle 2>/dev/null || true

# Screenshots
defaults delete com.apple.screencapture location 2>/dev/null || true
defaults delete com.apple.screencapture type 2>/dev/null || true

# Desktop services
defaults delete com.apple.desktopservices DSDontWriteNetworkStores 2>/dev/null || true

killall Dock Finder SystemUIServer 2>/dev/null || true

echo "   Done."

echo ""
echo "  ╭─────────────────────────────────────╮"
echo "  │  ✅ cutie-mac has been removed.     │"
echo "  │                                     │"
echo "  │  System preferences reverted.        │"
echo "  │  Restart to fully clean up.          │"
echo "  ╰─────────────────────────────────────╯"
echo ""
