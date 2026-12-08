# ZORIA - Puesta a punto de equipos nuevos
# Uso: abrir PowerShell COMO ADMINISTRADOR y pegar:
#   irm https://www.zoriadigital.es/setup.ps1 | iex
#
# Instala Google Chrome, WinRAR, VLC y Adobe Acrobat Reader con winget
# (solo los que no esten ya instalados),
# crea el acceso directo "Soporte ZORIA", comprueba la activacion de
# Windows y abre Windows Update para dejar el equipo al dia.

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

function Titulo($t) { Write-Host ''; Write-Host "  $t" -ForegroundColor Cyan }
function Ok($t)     { Write-Host "    [OK] $t" -ForegroundColor Green }
function Aviso($t)  { Write-Host "    [!]  $t" -ForegroundColor Yellow }

Write-Host ''
Write-Host '  =========================================' -ForegroundColor Cyan
Write-Host '     ZORIA  -  Puesta a punto del equipo' -ForegroundColor Cyan
Write-Host '  =========================================' -ForegroundColor Cyan

# 1. Comprobar que se ejecuta como administrador
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
  Aviso 'PowerShell no esta abierto como administrador.'
  Aviso 'Cierralo, busca PowerShell en Inicio > clic derecho > "Ejecutar como administrador" y vuelve a pegar la linea.'
  return
}

# 2. Asegurar que winget esta disponible (en equipos recien instalados a veces falta registrarlo)
Titulo 'Preparando el instalador de programas (winget)...'
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  try { Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction Stop } catch {}
  Start-Sleep -Seconds 3
}
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  Aviso 'winget no esta disponible todavia. Abre Microsoft Store, actualiza "Instalador de aplicaciones" y vuelve a ejecutar este script.'
  return
}
Ok 'winget listo'

# 3. Programas a instalar (Id de winget : nombre visible)
$programas = [ordered]@{
  'Google.Chrome'                 = 'Google Chrome'
  'RARLab.WinRAR'                 = 'WinRAR'
  'VideoLAN.VLC'                  = 'VLC (videos y musica)'
  'Adobe.Acrobat.Reader.64-bit'   = 'Adobe Acrobat Reader (PDF)'
}

Titulo 'Instalando programas...'
foreach ($id in $programas.Keys) {
  $nombre = $programas[$id]
  Write-Host "    -> $nombre ..." -NoNewline
  # Si ya esta instalado (por winget o de cualquier otra forma), no se toca
  $ya = winget list --id $id -e --accept-source-agreements --disable-interactivity 2>$null | Out-String
  if ($LASTEXITCODE -eq 0 -and $ya -match [regex]::Escape($id)) { Write-Host ' ya estaba instalado, se omite' -ForegroundColor DarkGray; continue }
  winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity *> $null
  if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189) { Write-Host ' hecho' -ForegroundColor Green }
  else { Write-Host " revisar (codigo $LASTEXITCODE)" -ForegroundColor Yellow }
}

# 4. Acceso directo de Soporte ZORIA en el escritorio
Titulo 'Creando el acceso directo de Soporte ZORIA...'
try {
  Invoke-Expression (Invoke-RestMethod 'https://www.zoriadigital.es/soporte/instalar.ps1')
} catch { Aviso 'No se pudo crear el acceso directo de soporte.' }

# 5. Comprobar la activacion de Windows
Titulo 'Comprobando la activacion de Windows...'
$lic = Get-CimInstance SoftwareLicensingProduct -Filter "PartialProductKey IS NOT NULL AND ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f'" -ErrorAction SilentlyContinue |
       Where-Object { $_.LicenseStatus -eq 1 }
if ($lic) { Ok 'Windows esta activado.' }
else {
  Aviso 'Windows NO esta activado. Conecta a internet y espera unos minutos:'
  Aviso 'si el equipo trae licencia de fabrica se activa solo. Si no, introduce una clave original en Configuracion > Sistema > Activacion.'
}

# 6. Abrir Windows Update para dejar el equipo al dia
Titulo 'Abriendo Windows Update...'
Start-Process 'ms-settings:windowsupdate'
Ok 'Pulsa "Buscar actualizaciones" e instala todo antes de entregar el equipo.'

Write-Host ''
Write-Host '  Listo. Equipo preparado por ZORIA.' -ForegroundColor Green
Write-Host ''
