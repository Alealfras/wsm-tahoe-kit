# Aplica ajustes seguros de fluidez dentro de macOS Tahoe 26.3 (PR #9 + Accesibilidad/Dock).
# Ejecutar mientras la VM de macOS esta encendida.
param(
    [string]$Name = 'default'
)
$ErrorActionPreference = 'Stop'
$wsm = Join-Path $env:LOCALAPPDATA 'wsm\wsm.exe'
if (-not (Test-Path $wsm)) { throw "No se encontro wsm.exe en $wsm" }

$guestScript = @'
set -e
# Efectos visuales ligeros (reduce el peso de Liquid Glass en reims-vgpu)
defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null || true
defaults write com.apple.universalaccess reduceTransparency -bool true 2>/dev/null || true

# Dock mas rapido y efecto Escala en lugar de Genie
defaults write com.apple.dock mineffect -string scale
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock expose-animation-duration -float 0.1
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.15

# Ventanas sin animaciones pesadas
defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001

# Estabilidad de Metal/Dock/iconservicesagent en Tahoe (PR #9)
launchctl setenv METAL_ERROR_MODE 5 2>/dev/null || true

# Reiniciar Dock para aplicar los cambios
killall Dock 2>/dev/null || true
echo "OPTIMIZACIONES_APLICADAS"
'@

$guestScript | & $wsm exec --name $Name -- "tr -d '\r' | sh -s"
Write-Host "Listo. Si macOS protege 'Reducir transparencia' / 'Reducir movimiento', activalos en Ajustes del Sistema -> Accesibilidad -> Pantalla." -ForegroundColor Yellow
