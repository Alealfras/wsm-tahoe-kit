# Arranca WSM con los arreglos de PR #14 (sin overlays implicitos de Vulkan) y PR #9 (log=warn).
# No afecta a tus juegos ni apps de Windows: solo aplica al proceso QEMU/reims-vgpu.
param(
    [string]$Name = 'default'
)
$ErrorActionPreference = 'Stop'

# Aviso si se ejecuta como Administrador (puede causar 'wsmd did not start' / Acceso denegado a sesiones normales)
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($isAdmin) {
    Write-Warning "Estas ejecutando esto como Administrador. WSM NO necesita permisos de admin y puede dejar wsmd bloqueado para terminales normales."
}

# Desactiva overlays implicitos de Vulkan (NVIDIA Overlay, Steam, RTSS, EOS, OBS) solo para QEMU/reims-vgpu (PR #14)
$env:VK_LOADER_LAYERS_DISABLE = '~implicit~'
$env:DISABLE_VK_LAYER_VALVE_steam_overlay_1 = '1'
$env:DISABLE_VK_LAYER_VALVE_steam_fossilize_1 = '1'
$env:DISABLE_RTSS_VK_LAYER = '1'
$env:EOS_OVERLAY_DISABLE = '1'
$env:DISABLE_VK_LAYER_NV_present_1 = '1'
$env:DISABLE_VK_LAYER_OBS_HOOK_1 = '1'

# Reduce overhead de logging en disco (PR #9)
$env:REIMS_VGPU_LOG = 'warn'

$wsm = Join-Path $env:LOCALAPPDATA 'wsm\wsm.exe'
if (-not (Test-Path $wsm)) {
    throw "No se encontro wsm.exe en $wsm. Ejecuta primero .\scripts\install-wsm.ps1"
}

Write-Host "Iniciando instancia '$Name' (sin overlays Vulkan implicitos, log=warn)..." -ForegroundColor Cyan
Write-Host "Tip: si ves pantalla negra al arrancar, espera a 'session up'. Pulsa Ctrl+Alt+F para pantalla completa." -ForegroundColor DarkGray
& $wsm gui start --name $Name
