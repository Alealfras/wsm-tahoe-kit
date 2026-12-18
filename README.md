# wsm-tahoe-kit

Kit de instalación, parches y scripts de optimización para ejecutar **macOS Tahoe 26.3** con aceleración GPU (**Metal 2 → Vulkan**) en **Windows 11** usando [HemantKArya/WSM](https://github.com/HemantKArya/WSM) (`reims-vgpu v0.3.0`).

> **Nota legal:** este repositorio **no** incluye binarios de Apple, imágenes ISO ni `wsm-setup.zip`. Debes aportar tu propia imagen legal de macOS Tahoe 26.3; los scripts descargan WSM directamente desde las releases oficiales de GitHub.

> Es importante que se apliquen las optimizaciones que se proponen en el repositorio porque en mi caso mejora bastante la experiencia. Salu2.

---

## Requisitos

Que quede clara una cosa, esta es una VM que instala Tahoe x86_64, NO ARM. x86 tiene los días contados en MacOS, siendo Tahoe la última versión compatible con esta arquitectura. Golden Gate **NO ESTÁ SOPORTADO**. Una cosa que me he dado cuenta es que homebrew (el instalador de paquetes que se instala por excelencia en las terminales de MacOS) funciona pocho, pocho, pero pocho, POCHO. Se dan alternativas a esta (busca en Google).

Este fork adaptado con ayuda de Helium lo he probado con las siguientes características:
- **CPU**: Ryzen 7 5700X
- **RAM**: 32GB DDR4 3200MHZ
- **GPU**: Nvidia Ada Lovelace (es la 4060ti de 16GB)
- **Requisitos de almacenamiento**: Mientras no lo pongas en una SD tira palante. Que sea SSD a poder ser.
- **Sistema Operativo**: Windows 11. Linux tiene un caso diferente. Míralo si quieres en la carpeta linux.

  <img width="736" height="726" alt="image" src="https://github.com/user-attachments/assets/680b05a9-0bf7-4a70-b3d5-ebf1d504b49e" />

De aquí para bajo son las instrucciones que me ha dado la IA (lo he visto eh, no escupo sin saber)
---

## Guía paso a paso

### 1. Instalar WSM y comprobar el sistema
Desde una **PowerShell normal (sin Administrador)**:

```powershell
.\scripts\install-wsm.ps1
```

Este script descarga la última release de `HemantKArya/WSM`, verifica el **SHA256**, ejecuta `install.ps1` y lanza `wsm doctor --fix`.

> **Importante:** no ejecutes `wsm` en una terminal de Administrador. Si lo haces, `wsmd.exe` quedará elevado y dará `wsmd did not start` / `Acceso denegado` a las terminales normales.

Abre una **nueva PowerShell normal** para cargar el `PATH`.

---

### 2. Construir la imagen base de macOS Tahoe 26.3
Tarda entre **1 y 2 horas** de forma desatendida:

```powershell
wsm base build --iso "RUTA\A\TU\macOS Tahoe 26.3.iso"
```

#### Fix si la fase 2 se queda en `Boot0001 Not Found` / `EFI Shell>`
Si tras `startosinstall` la VM cae en la consola UEFI `Shell>` y vence el timeout de `5400s`, **no borres nada** — reanuda desde la fase 2 conservando el disco ya preparado:

```powershell
wsm base build --iso "RUTA\A\TU\macOS Tahoe 26.3.iso" --from-stage 2 --resume-install
```

---

### 3. Crear la instancia con GPU
```powershell
wsm create --gpu --ram 4096
```

#### ¿Quieres probar 8 GB de RAM (`8192`)?
Si tu PC tiene 32 GB de RAM, con la VM apagada (`wsm stop`), edita:
```
%LOCALAPPDATA%\wsm\instances\default\manifest.toml
```
y cambia `ram_mib = 4096` por `ram_mib = 8192`.
*(En el `RESULTS.md` de WSM v0.1 se advierte de posibles fallos de GPU con 8 GB en algunos equipos; si te diera errores gráficos, vuelve a `4096` o prueba `6144`.)*

---

### 4. Arrancar macOS (sin overlays de Vulkan y con menos overhead de logs)
```powershell
.\scripts\start-mac.ps1
```

Este launcher aplica **solo al proceso de QEMU** (sin afectar a tus juegos de Windows):
- **PR #14:** `VK_LOADER_LAYERS_DISABLE=~implicit~` + desactivar overlays implícitos de Vulkan (NVIDIA Overlay, Steam, RTSS, EOS, OBS), que pueden congelar o ralentizar `Reims vGPU`.
- **PR #9:** `REIMS_VGPU_LOG=warn`, evitando inundar el disco con logs `info` cada segundo.

---

### 5. Arreglar la pantalla negra con solo el cursor (Issue #2 / PR #4)
En macOS Tahoe 26.3, `Installer Progress.app` puede quedarse atascado en primer plano (`level = 994`) tapando todo el escritorio en negro mientras el cursor sigue funcionando.

Con la VM encendida, ejecuta una sola vez:

```powershell
.\scripts\fix-black-screen.ps1
```

Esto:
1. Cierra `Installer Progress` al instante (el escritorio aparece de golpe).
2. Parchea `/usr/local/libexec/wsm-gui` (con copia de seguridad en `.bak`) para que lo cierre automáticamente en cada arranque futuro.

> **Nota:** en los próximos arranques con `.\scripts\start-mac.ps1`, espera a que en PowerShell aparezca **`session up`** (es el momento en que el parche cierra `Installer Progress`).

---

### 6. Optimizaciones de fluidez dentro de macOS
Con la VM encendida:

```powershell
.\scripts\optimize-macos.ps1
```

Aplica:
- Efecto **`scale`** en el Dock y animaciones de Dock/ventanas desactivadas.
- **`METAL_ERROR_MODE=5`** (PR #9, estabilidad del Dock y `iconservicesagent` en Tahoe).
- Intenta activar `reduceMotion` y `reduceTransparency` (si macOS protege ese dominio, actívalos en *Ajustes del Sistema → Accesibilidad → Pantalla* — es lo que más alivia el renderizado de *Liquid Glass* en `reims-vgpu`).

*(Opcional)* En `manifest.toml` puedes cambiar `display = "1920x1080"` a `display = "1280x720"` para ganar más FPS.

---

### 7. (Opcional) Cambiar la contraseña de `dev` manteniendo el autologin
WSM genera una contraseña aleatoria interna y la guarda en `/etc/kcpassword`. Para poner la tuya de forma interactiva:

```powershell
.\scripts\set-dev-password.ps1
```

---

### 8. (Opcional) Entorno dev: Oh My Zsh + `agnoster` + MesloLGS NF + VS Code
```powershell
.\scripts\setup-dev-env.ps1
```

Instala y configura:
- **Oh My Zsh** con tema **`agnoster`** (`DEFAULT_USER="dev"`).
- Plugins: `git`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-completions`.
- Fuente Powerline/Nerd Font **`MesloLGS NF`** en `~/Library/Fonts` y perfil por defecto de `Terminal.app`.
- Si **Visual Studio Code** está instalado en `/Applications`: activa **`editor.cursorSmoothCaretAnimation: "on"`**, `cursorBlinking: "smooth"`, `smoothScrolling`, fuente `MesloLGS NF` en la terminal integrada y enlaza el comando **`code`** en `/usr/local/bin/code`.

---

## Trucos y notas útiles

- **Pantalla completa:** pulsa **`Ctrl + Alt + F`** en la ventana `Reims vGPU` (y otra vez para salir).
- **Aviso *"The disk you attached was not readable"*:** pulsa **`Ignore`** (es el disco de configuración de WSM; no le des a *Initialize*).
- **Teclado en español:** *Ajustes del Sistema → Teclado → Fuentes de entrada → Editar… → `+` → Español - ISO*.
- **Homebrew en Intel:** Homebrew movió macOS `x86_64` a Tier 3 (sin *bottles* precompilados). La alternativa recomendada en Intel/Tahoe es [MacPorts](https://www.macports.org/).
- **No era cosa del driver de NVIDIA:** si viste pantalla negra en algún momento, el problema era `Installer Progress` (Issue #2), no el driver de NVIDIA.
- **Estado de `wsm-gui` / gráficos:** en *Acerca de este Mac*, *"Apple Paravirtualized Graphics Device 64 MB"* es solo el valor cosmético que reporta el dispositivo virtual; por debajo `reims-vgpu` usa tu GPU real por Vulkan.

---

## ¿Y en Linux?

`HemantKArya/WSM` es solo para Windows, pero en Linux puedes usar **[steelbrain/reims-vgpu](https://github.com/steelbrain/reims-vgpu)** de forma nativa con KVM/QEMU (y reutilizar los scripts de optimización, Oh My Zsh, VS Code y contraseña por SSH). Mira la guía en [linux/README.md](linux/README.md).

---

## Créditos

- [HemantKArya/WSM](https://github.com/HemantKArya/WSM) y sus PRs abiertos: **#4** (`Installer Progress`), **#9** (`METAL_ERROR_MODE=5`, `REIMS_VGPU_LOG=warn`, fixes de build), **#14** (desactivar overlays implícitos de Vulkan).
- [aljus7/reims-vgpu](https://github.com/aljus7/reims-vgpu) y [steelbrain/reims-vgpu](https://github.com/steelbrain/reims-vgpu).
- [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) y fuentes `MesloLGS NF` ([romkatv/powerlevel10k-media](https://github.com/romkatv/powerlevel10k-media)).
