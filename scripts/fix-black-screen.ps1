# Arregla el bug de pantalla negra con solo el cursor en macOS Tahoe 26.3 (HemantKArya/WSM Issue #2 / PR #4).
# 1) Cierra inmediatamente 'Installer Progress' (atascado en SkyLight window level 994).
# 2) Parchea /usr/local/libexec/wsm-gui de forma permanente e idempotente.
param(
    [string]$Name = 'default'
)
$ErrorActionPreference = 'Stop'
$wsm = Join-Path $env:LOCALAPPDATA 'wsm\wsm.exe'
if (-not (Test-Path $wsm)) { throw "No se encontro wsm.exe en $wsm" }

$guestScript = @'
set -e
# Cierra inmediatamente cualquier cortina Installer Progress atascada
pkill -9 -x "Installer Progress" 2>/dev/null || true

p=/usr/local/libexec/wsm-gui
if [ ! -f "$p" ]; then
  echo "No se encontro $p" >&2
  exit 1
fi

if grep -q 'Installer Progress' "$p"; then
  echo "ALREADY_PATCHED"
else
  [ -f "$p.bak" ] || cp "$p" "$p.bak"
  awk '
  { print }
  /^[[:space:]]*apply_user_preferences$/ { print "            pkill -9 -x \"Installer Progress\" 2>/dev/null || true" }
  /^[[:space:]]*start_session \|\| exit 1$/ { print "        pkill -9 -x \"Installer Progress\" 2>/dev/null || true" }
  ' "$p" > "$p.new"
  tr -d '\r' < "$p.new" > "$p.clean"
  sh -n "$p.clean"
  chmod 755 "$p.clean"
  mv "$p.clean" "$p"
  rm -f "$p.new"
  echo "PATCHED_OK"
fi

grep -n 'Installer Progress' "$p"
'@

$guestScript | & $wsm exec --name $Name -- "tr -d '\r' | sudo sh -s"
Write-Host "Listo. Installer Progress cerrado y /usr/local/libexec/wsm-gui parcheado para futuros arranques." -ForegroundColor Green
