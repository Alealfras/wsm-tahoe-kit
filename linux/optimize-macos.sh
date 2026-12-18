#!/usr/bin/env bash
# Aplica ajustes seguros de fluidez dentro de macOS Tahoe via SSH.
# Uso: ./linux/optimize-macos.sh usuario@host [puerto]
set -euo pipefail

TARGET="${1:-dev@127.0.0.1}"
PORT="${2:-22}"
# shellcheck disable=SC2086
ssh ${SSH_OPTS:-} -p "$PORT" "$TARGET" 'sh -s' <<'EOF'
set -e
defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null || true
defaults write com.apple.universalaccess reduceTransparency -bool true 2>/dev/null || true

defaults write com.apple.dock mineffect -string scale
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock expose-animation-duration -float 0.1
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.15

defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001

launchctl setenv METAL_ERROR_MODE 5 2>/dev/null || true
killall Dock 2>/dev/null || true
echo "OPTIMIZACIONES_APLICADAS"
EOF
echo "Listo. Si macOS protege 'Reducir transparencia' / 'Reducir movimiento', activalos en Ajustes del Sistema -> Accesibilidad -> Pantalla."
