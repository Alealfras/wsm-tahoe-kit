# Instala Oh My Zsh (agnoster), plugins (autosuggestions, syntax-highlighting, completions),
# fuente MesloLGS NF (Powerline/Nerd Font), y configura Terminal.app + VS Code (smooth caret + comando `code`).
param(
    [string]$Name = 'default'
)
$ErrorActionPreference = 'Stop'
$wsm = Join-Path $env:LOCALAPPDATA 'wsm\wsm.exe'
if (-not (Test-Path $wsm)) { throw "No se encontro wsm.exe en $wsm" }

$guestScript = @'
set -e

# 1. Oh My Zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ] || git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ] || git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
[ -d "$ZSH_CUSTOM/plugins/zsh-completions" ] || git clone --depth=1 https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM/plugins/zsh-completions"

# 2. Fuentes Powerline/Nerd Font (MesloLGS NF)
mkdir -p "$HOME/Library/Fonts"
BASE="https://github.com/romkatv/powerlevel10k-media/raw/master"
for f in "MesloLGS%20NF%20Regular.ttf" "MesloLGS%20NF%20Bold.ttf" "MesloLGS%20NF%20Italic.ttf" "MesloLGS%20NF%20Bold%20Italic.ttf"; do
  name=$(echo "$f" | sed 's/%20/ /g')
  [ -f "$HOME/Library/Fonts/$name" ] || curl -fsSL "$BASE/$f" -o "$HOME/Library/Fonts/$name"
done

# 3. Configurar ~/.zshrc
[ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$HOME/.zshrc.bak"
perl -i -pe 's/^ZSH_THEME=.*/ZSH_THEME="agnoster"/' "$HOME/.zshrc"
perl -i -pe 's/^plugins=\(.*\)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting zsh-completions)/' "$HOME/.zshrc"
if ! grep -q "zsh-completions/src" "$HOME/.zshrc"; then
  perl -i -pe 's{^(source \$ZSH/oh-my-zsh\.sh)}{fpath+=\${ZSH_CUSTOM:-\${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src\n$1}' "$HOME/.zshrc"
fi
if ! grep -q "DEFAULT_USER=" "$HOME/.zshrc"; then
  cat >> "$HOME/.zshrc" <<'EOF'

DEFAULT_USER="dev"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
export LANG=en_US.UTF-8
EOF
fi
zsh -n "$HOME/.zshrc"

# 4. Fuente por defecto en Terminal.app
UID_NUM=$(id -u)
sudo launchctl asuser "$UID_NUM" /usr/bin/osascript \
  -e 'tell application "Terminal" to set font name of default settings to "MesloLGS NF"' \
  -e 'tell application "Terminal" to set font size of default settings to 13' 2>/dev/null || true

# 5. VS Code: smooth caret + fuente terminal + symlink `code`
if [ -d "/Applications/Visual Studio Code.app" ]; then
  SETTINGS_DIR="$HOME/Library/Application Support/Code/User"
  SETTINGS_FILE="$SETTINGS_DIR/settings.json"
  mkdir -p "$SETTINGS_DIR"
  [ -f "$SETTINGS_FILE" ] || echo '{}' > "$SETTINGS_FILE"
  cp "$SETTINGS_FILE" "$SETTINGS_FILE.bak"

  /usr/bin/osascript -l JavaScript -e '
  ObjC.import("Foundation");
  var path = "'"$SETTINGS_FILE"'";
  var nsData = $.NSData.dataWithContentsOfFile(path);
  var str = $.NSString.alloc.initWithDataEncoding(nsData, $.NSUTF8StringEncoding).js;
  var obj = {};
  try { obj = JSON.parse(str); } catch (e) { obj = {}; }
  obj["editor.cursorBlinking"] = "smooth";
  obj["editor.cursorSmoothCaretAnimation"] = "on";
  obj["editor.smoothScrolling"] = true;
  obj["terminal.integrated.fontFamily"] = "MesloLGS NF";
  obj["terminal.integrated.cursorBlinking"] = true;
  obj["terminal.integrated.cursorStyle"] = "line";
  obj["terminal.integrated.smoothScrolling"] = true;
  var out = $.NSString.alloc.initWithUTF8String(JSON.stringify(obj, null, 4) + "\n");
  out.writeToFileAtomicallyEncodingError(path, true, $.NSUTF8StringEncoding, null);
  '

  if [ -x "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]; then
    sudo mkdir -p /usr/local/bin
    sudo ln -sf "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" /usr/local/bin/code
  fi
fi

echo "DEV_ENV_OK"
'@

$guestScript | & $wsm exec --name $Name -- "tr -d '\r' | sh -s"
Write-Host "Listo. Abre una nueva ventana de Terminal (o ejecuta 'exec zsh') y recarga VS Code." -ForegroundColor Green
