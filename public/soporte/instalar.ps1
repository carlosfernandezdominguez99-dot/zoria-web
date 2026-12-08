# ZORIA - Instala el acceso directo "Soporte ZORIA" en el escritorio.
# Uso (en PowerShell, sin ser administrador):
#   irm https://www.zoriadigital.es/soporte/instalar.ps1 | iex
#
# Crea una carpeta en %LOCALAPPDATA%\ZORIA con el icono y un pequeno
# script que, al abrir el acceso directo, lee los datos basicos del equipo
# (marca, modelo, n. de serie, procesador, RAM, disco y Windows) y abre
# la pagina de soporte con esos datos ya rellenos. No envia nada por si
# solo: el cliente decide si manda la consulta desde la web.

$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:LOCALAPPDATA 'ZORIA'
New-Item -ItemType Directory -Force -Path $dir | Out-Null

# Icono
$ico = Join-Path $dir 'zoria.ico'
Invoke-WebRequest -UseBasicParsing -Uri 'https://www.zoriadigital.es/soporte/zoria.ico' -OutFile $ico

# Fecha de entrega (se guarda solo la primera vez)
$cfg = Join-Path $dir 'entrega.txt'
if (-not (Test-Path $cfg)) { (Get-Date -Format 'yyyy-MM-dd') | Set-Content -Path $cfg -Encoding ascii }

# Script que abre la pagina de soporte con los datos del equipo
$abrir = Join-Path $dir 'abrir-soporte.ps1'
@'
$ErrorActionPreference = 'SilentlyContinue'
function Q($v) { if ($null -eq $v) { '' } else { [uri]::EscapeDataString(("$v").Trim()) } }
$cs   = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$os   = Get-CimInstance Win32_OperatingSystem
$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$ver  = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion
$ram  = [math]::Round($cs.TotalPhysicalMemory / 1GB)
$tot  = [math]::Round($disk.Size / 1GB)
$lib  = [math]::Round($disk.FreeSpace / 1GB)
$ent  = Get-Content (Join-Path $env:LOCALAPPDATA 'ZORIA\entrega.txt') -ErrorAction SilentlyContinue
$url = 'https://www.zoriadigital.es/soporte?pc=1' +
  '&marca='  + (Q $cs.Manufacturer) +
  '&modelo=' + (Q $cs.Model) +
  '&serie='  + (Q $bios.SerialNumber) +
  '&cpu='    + (Q $cpu.Name) +
  '&ram='    + (Q $ram) +
  '&disco='  + (Q "$lib/$tot") +
  '&so='     + (Q "$($os.Caption) $ver") +
  '&nombre_pc=' + (Q $env:COMPUTERNAME) +
  '&entrega=' + (Q $ent)
Start-Process $url
'@ | Set-Content -Path $abrir -Encoding utf8

# Acceso directo en el escritorio
$desktop = [Environment]::GetFolderPath('Desktop')
$lnk = Join-Path $desktop 'Soporte ZORIA.lnk'
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($lnk)
$sc.TargetPath = (Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe')
$sc.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$abrir`""
$sc.IconLocation = "$ico,0"
$sc.Description = 'Soporte tecnico ZORIA'
$sc.WindowStyle = 7
$sc.Save()

Write-Host ''
Write-Host '  Listo: acceso directo "Soporte ZORIA" creado en el escritorio.' -ForegroundColor Green
Write-Host ''
