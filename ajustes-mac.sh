#!/usr/bin/env bash
# Ajustes de macOS para el Mac mini / MacBook Air de Germán
# Uso: bash ~/dotfiles/ajustes-mac.sh
set -e

echo "→ Finder: extensiones, barra de ruta y de estado"
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"   # vista de lista
defaults write com.apple.finder _FXSortFoldersFirst -bool true         # carpetas primero
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true  # sin .DS_Store en red (Samba)

echo "→ Teclado: repetición rápida"
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false   # mantener tecla = repetir, no acentos

echo "→ Dock: ocultar automáticamente y sin apps recientes"
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock show-recents -bool false

echo "→ Capturas de pantalla en ~/Pictures/Capturas (PNG)"
mkdir -p "$HOME/Pictures/Capturas"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Capturas"
defaults write com.apple.screencapture type -string "png"

echo "→ Reiniciando Finder y Dock"
killall Finder Dock SystemUIServer 2>/dev/null || true

echo "✔ Listo. Algunos cambios (teclado) se notan tras cerrar sesión."
