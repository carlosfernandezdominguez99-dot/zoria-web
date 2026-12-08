# ZORIA - Puesta a punto de equipos
# Uso: abrir PowerShell COMO ADMINISTRADOR y pegar:
#   irm https://www.zoriadigital.es/setup.ps1 | iex
#
# Menu con: instalar programas (solo los que falten), acceso directo de
# Soporte ZORIA, comprobar la activacion de Windows y meter una clave
# original, instalar Microsoft 365 oficial y abrir Windows Update.

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

function Titulo($t) { Write-Host ''; Write-Host "  $t" -ForegroundColor Cyan }
function Ok($t)     { Write-Host "    [OK] $t" -ForegroundColor Green }
function Aviso($t)  { Write-Host "    [!]  $t" -ForegroundColor Yellow }
function Pausa      { Write-Host ''; Read-Host '  Pulsa Enter para volver al menu' | Out-Null }

# --- Comprobaciones previas -------------------------------------------------
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
  Aviso 'PowerShell no esta abierto como administrador.'
  Aviso 'Cierralo, busca PowerShell en Inicio > clic derecho > "Ejecutar como administrador" y vuelve a pegar la linea.'
  return
}

function Preparar-Winget {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    try { Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction Stop } catch {}
    Start-Sleep -Seconds 3
  }
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Aviso 'winget no esta disponible. Abre Microsoft Store, actualiza "Instalador de aplicaciones" y vuelve a intentarlo.'
    return $false
  }
  return $true
}

function Instalar-Paquete($id, $nombre) {
  Write-Host "    -> $nombre ..." -NoNewline
  # Si ya esta instalado (por winget o de cualquier otra forma), no se toca
  $ya = winget list --id $id -e --accept-source-agreements --disable-interactivity 2>$null | Out-String
  if ($LASTEXITCODE -eq 0 -and $ya -match [regex]::Escape($id)) { Write-Host ' ya estaba instalado, se omite' -ForegroundColor DarkGray; return }
  winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity *> $null
  if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189) { Write-Host ' hecho' -ForegroundColor Green }
  else { Write-Host " revisar (codigo $LASTEXITCODE)" -ForegroundColor Yellow }
}

# --- 1. Programas -----------------------------------------------------------
function Opcion-Programas {
  Titulo 'Instalando programas (se omiten los que ya esten)...'
  if (-not (Preparar-Winget)) { return }
  $programas = [ordered]@{
    'Google.Chrome'               = 'Google Chrome'
    'RARLab.WinRAR'               = 'WinRAR'
    'VideoLAN.VLC'                = 'VLC (videos y musica)'
    'Adobe.Acrobat.Reader.64-bit' = 'Adobe Acrobat Reader (PDF)'
  }
  foreach ($id in $programas.Keys) { Instalar-Paquete $id $programas[$id] }
}

# --- 2. Soporte ZORIA -------------------------------------------------------
function Opcion-Soporte {
  Titulo 'Creando el acceso directo de Soporte ZORIA...'
  try { Invoke-Expression (Invoke-RestMethod 'https://www.zoriadigital.es/soporte/instalar.ps1') }
  catch { Aviso 'No se pudo crear el acceso directo de soporte.' }
}

# --- 3. Windows: comprobar activacion y meter clave original ---------------
function Estado-Windows {
  $p = Get-CimInstance SoftwareLicensingProduct -Filter "PartialProductKey IS NOT NULL AND ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f'" -ErrorAction SilentlyContinue |
       Sort-Object LicenseStatus | Select-Object -Last 1
  return $p
}
function Opcion-Windows {
  Titulo 'Activacion de Windows'
  $p = Estado-Windows
  if ($p -and $p.LicenseStatus -eq 1) {
    Ok "Windows ya esta activado ($($p.Name)). No hay que hacer nada."
    return
  }
  Aviso 'Windows no esta activado.'
  Write-Host '    Si el portatil trae licencia de fabrica, basta con conectarlo a internet y esperar.'
  Write-Host '    Puedes probar ahora a activarlo con la licencia de fabrica o meter una clave original.'
  Write-Host ''
  Write-Host '    [1] Intentar activar con la licencia de fabrica (OEM)'
  Write-Host '    [2] Introducir una clave de producto original'
  Write-Host '    [0] Volver'
  $o = Read-Host '    Elige'
  switch ($o) {
    '1' {
      $oem = (Get-CimInstance SoftwareLicensingService).OA3xOriginalProductKey
      if ($oem) { cscript //nologo "$env:WINDIR\System32\slmgr.vbs" /ipk $oem | Out-Null; cscript //nologo "$env:WINDIR\System32\slmgr.vbs" /ato }
      else { Aviso 'Este equipo no tiene clave de fabrica grabada en la placa. Necesitas una clave original.' }
    }
    '2' {
      $k = (Read-Host '    Clave (XXXXX-XXXXX-XXXXX-XXXXX-XXXXX)').Trim()
      if ($k -match '^([A-Z0-9]{5}-){4}[A-Z0-9]{5}$') {
        cscript //nologo "$env:WINDIR\System32\slmgr.vbs" /ipk $k
        cscript //nologo "$env:WINDIR\System32\slmgr.vbs" /ato
      } else { Aviso 'El formato de la clave no es valido.' }
    }
  }
  $p = Estado-Windows
  if ($p -and $p.LicenseStatus -eq 1) { Ok 'Windows activado correctamente.' } else { Aviso 'Windows sigue sin activar.' }
}

# --- 4. Microsoft 365 (Office) oficial -------------------------------------
function Opcion-Office {
  Titulo 'Microsoft 365 (Word, Excel, PowerPoint, Outlook)'
  Write-Host '    Se instala la version oficial de Microsoft. Al abrir Word se inicia sesion con'
  Write-Host '    la cuenta Microsoft del cliente: ahi activa su licencia o la prueba gratis de 1 mes.'
  $o = Read-Host '    Instalar ahora? (S/N)'
  if ($o -notmatch '^[sS]') { return }
  if (-not (Preparar-Winget)) { return }
  Instalar-Paquete 'Microsoft.Office' 'Microsoft 365 Apps'
}

# --- 5. Windows Update ------------------------------------------------------
function Opcion-Update {
  Titulo 'Abriendo Windows Update...'
  Start-Process 'ms-settings:windowsupdate'
  Ok 'Pulsa "Buscar actualizaciones" e instala todo antes de entregar el equipo.'
}

# --- 6. Fondo de pantalla ZORIA (funciona aunque Windows no este activado) --
function Opcion-Fondo {
  Titulo 'Fondo de pantalla ZORIA'
  $fondos = @('seda','plata','perla','contorno','cristal','sierra','topografico','relieve','cinta','esferas','isometrico','aurora','bauhaus','tech','estela','claro','turquesa','horizonte')
  for ($i=0; $i -lt $fondos.Count; $i++) { Write-Host ("    [{0,2}] {1}" -f ($i+1), $fondos[$i]) }
  $n = Read-Host '    Numero del fondo'
  if (-not ($n -as [int]) -or [int]$n -lt 1 -or [int]$n -gt $fondos.Count) { Aviso 'Opcion no valida.'; return }
  $nombre = $fondos[[int]$n-1]
  Add-Type -AssemblyName System.Windows.Forms
  $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $formato = if (($b.Width / $b.Height) -lt 1.7) { '16-10' } else { '16-9' }
  $dir = Join-Path $env:LOCALAPPDATA 'ZORIA'; New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $img = Join-Path $dir "fondo-$nombre-$formato.png"
  Invoke-WebRequest -UseBasicParsing -Uri "https://www.zoriadigital.es/fondos/zoria-$nombre-$formato.png" -OutFile $img
  Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name WallpaperStyle -Value '10'
  Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name TileWallpaper -Value '0'
  if (-not ('ZoriaFondo' -as [type])) {
    Add-Type 'using System.Runtime.InteropServices; public class ZoriaFondo { [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int SystemParametersInfo(int a, int b, string c, int d); }'
  }
  [ZoriaFondo]::SystemParametersInfo(20, 0, $img, 3) | Out-Null
  Ok "Fondo '$nombre' ($formato) puesto."
}

# --- Menu -------------------------------------------------------------------
do {
  Clear-Host
  $p = Estado-Windows
  $estado = if ($p -and $p.LicenseStatus -eq 1) { 'activado' } else { 'SIN ACTIVAR' }
  Write-Host ''
  Write-Host '  =========================================' -ForegroundColor Cyan
  Write-Host '     ZORIA  -  Puesta a punto del equipo' -ForegroundColor Cyan
  Write-Host '  =========================================' -ForegroundColor Cyan
  Write-Host "     Equipo: $env:COMPUTERNAME   |   Windows: $estado" -ForegroundColor DarkGray
  Write-Host ''
  Write-Host '    [1] Instalar programas (Chrome, WinRAR, VLC, Reader)'
  Write-Host '    [2] Crear acceso directo de Soporte ZORIA'
  Write-Host '    [3] Activacion de Windows (comprobar / clave original)'
  Write-Host '    [4] Instalar Microsoft 365 (Office) oficial'
  Write-Host '    [5] Abrir Windows Update'
  Write-Host '    [6] Poner fondo de pantalla ZORIA'
  Write-Host '    [9] Hacerlo todo (1, 2 y 5)'
  Write-Host '    [0] Salir'
  Write-Host ''
  $op = Read-Host '  Elige una opcion'
  switch ($op) {
    '1' { Opcion-Programas; Pausa }
    '2' { Opcion-Soporte;   Pausa }
    '3' { Opcion-Windows;   Pausa }
    '4' { Opcion-Office;    Pausa }
    '5' { Opcion-Update;    Pausa }
    '6' { Opcion-Fondo;     Pausa }
    '9' { Opcion-Programas; Opcion-Soporte; Opcion-Update; Pausa }
  }
} while ($op -ne '0')

Write-Host ''
Write-Host '  Hasta luego. Equipo preparado por ZORIA.' -ForegroundColor Green
Write-Host ''
