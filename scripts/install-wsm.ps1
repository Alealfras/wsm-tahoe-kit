# Descarga, verifica SHA256, instala la ultima release de HemantKArya/WSM y ejecuta wsm doctor --fix.
param(
    [string]$StagingDir = (Join-Path $PSScriptRoot '..\_wsm-setup')
)
$ErrorActionPreference = 'Stop'

Write-Host "Consultando ultima release de HemantKArya/WSM..." -ForegroundColor Cyan
$release = Invoke-RestMethod -Uri "https://api.github.com/repos/HemantKArya/WSM/releases/latest"
$zipAsset = $release.assets | Where-Object { $_.name -eq 'wsm-setup.zip' } | Select-Object -First 1
$sumAsset = $release.assets | Where-Object { $_.name -eq 'SHA256SUMS' } | Select-Object -First 1
if (-not $zipAsset -or -not $sumAsset) {
    throw "No se encontraron wsm-setup.zip o SHA256SUMS en la release $($release.tag_name)."
}

New-Item -ItemType Directory -Force -Path $StagingDir | Out-Null
$zipPath = Join-Path $StagingDir 'wsm-setup.zip'
$sumPath = Join-Path $StagingDir 'SHA256SUMS'
$extractDir = Join-Path $StagingDir 'extracted'

$ProgressPreference = 'SilentlyContinue'
Write-Host "Descargando WSM $($release.tag_name)..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $zipAsset.browser_download_url -OutFile $zipPath
Invoke-WebRequest -Uri $sumAsset.browser_download_url -OutFile $sumPath

$expected = ((Get-Content $sumPath | Where-Object { $_ -match 'wsm-setup\.zip' } | Select-Object -First 1) -split '\s+')[0].ToUpper()
$actual = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToUpper()
if ($expected -ne $actual) {
    throw "SHA256 invalido! Esperado: $expected | Actual: $actual"
}
Write-Host "SHA256 verificado correctamente." -ForegroundColor Green

if (Test-Path $extractDir) { Remove-Item -Recurse -Force $extractDir }
Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force

& (Join-Path $extractDir 'install.ps1')
$wsm = Join-Path $env:LOCALAPPDATA 'wsm\wsm.exe'
& $wsm doctor --fix
& $wsm doctor
Write-Host "`nWSM $($release.tag_name) instalado. Abre una nueva terminal antes de usar 'wsm' directamente." -ForegroundColor Green
