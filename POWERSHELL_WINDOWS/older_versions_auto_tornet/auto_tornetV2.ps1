# auto_tornet.ps1

# Verificar ejecución como Administrador
function Test-IsAdmin {
    $u = [Security.Principal.WindowsIdentity]::GetCurrent()
    $p = New-Object Security.Principal.WindowsPrincipal($u)
    return $p.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
}
if (-not (Test-IsAdmin)) {
    Write-Host 'ERROR: Este script debe ejecutarse como Administrador.' -ForegroundColor Red
    exit 1
}

# Directorio base del script
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Pedir parámetros de usuario
do {
    $intervalo = Read-Host 'Intervalo en segundos entre cambios de IP (entero positivo)'
} while (-not ($intervalo -match '^[1-9]\d*$'))

do {
    $count = Read-Host 'Número de cambios de IP (0 para indefinido)'
} while (-not ($count -match '^\d+$'))

# Rutas dinámicas basadas en la ubicación del script
$torDir   = Join-Path $scriptDir 'Tor'
$torExe   = Join-Path $torDir 'tor.exe'
$torrc    = Join-Path $torDir 'torrc'
$dataDir  = Join-Path $torDir 'Data'
$venvDir  = Join-Path $scriptDir 'venv-tornet'
$mainPy   = Join-Path $scriptDir 'tornet\main.py'

# Verificar Tor Expert Bundle
if (-not (Test-Path $torExe)) {
    Write-Host "ERROR: No se encontró tor.exe en $torExe" -ForegroundColor Red
    Write-Host "Por favor descargue e instale manualmente el Tor Expert Bundle:" -ForegroundColor Yellow
    Write-Host "1. Visite https://www.torproject.org/download/tor/" -ForegroundColor Yellow
    Write-Host "2. Seleccione 'Download Tor Expert Bundle' para Windows." -ForegroundColor Yellow
    Write-Host "3. Descomprima el ZIP en la carpeta: $torDir" -ForegroundColor Yellow
    Write-Host "4. Asegúrese de que el archivo tor.exe quede en: $torExe" -ForegroundColor Yellow
    exit 1
}

# Configurar torrc
if (-not (Test-Path $torrc)) {
    New-Item -Path $torrc -ItemType File -Force | Out-Null
}
$torrcContent = Get-Content $torrc -Raw
$required = @(
    'SocksPort 9050',
    'ControlPort 9051',
    'CookieAuthentication 1',
    "DataDirectory $dataDir"
)
foreach ($line in $required) {
    if ($torrcContent -notmatch [regex]::Escape($line)) {
        Add-Content -Path $torrc -Value $line
    }
}

# Crear DataDirectory
if (-not (Test-Path $dataDir)) {
    New-Item -Path $dataDir -ItemType Directory -Force | Out-Null
}

# Iniciar Tor si no está corriendo
if (-not (Get-Process -Name tor -ErrorAction SilentlyContinue)) {
    Start-Process -FilePath $torExe -ArgumentList "-f `"$torrc`"" -WindowStyle Hidden
    Start-Sleep -Seconds 5
}

# Verificar ControlPort
if (-not (Test-NetConnection -ComputerName 127.0.0.1 -Port 9051).TcpTestSucceeded) {
    Write-Host 'ERROR: ControlPort 9051 inaccesible.' -ForegroundColor Red
    exit 1
}

# Crear o activar entorno virtual
if (-not (Test-Path $venvDir)) {
    python -m venv $venvDir
}
& "$venvDir\Scripts\Activate.ps1"

# Instalar dependencias Python
python -m pip install --upgrade pip
python -m pip install stem requests[socks] tornet

# Verificar existencia de main.py
if (-not (Test-Path $mainPy)) {
    Write-Host "ERROR: No se encontró main.py en $mainPy" -ForegroundColor Red
    Write-Host "Ubicación actual del script: $scriptDir" -ForegroundColor Yellow
    exit 1
}

# Ejecutar script Python con rutas relativas
$pythonExe = Join-Path $venvDir 'Scripts\python.exe'
$arguments = "`"$mainPy`" --interval $intervalo --count $count --ctrl-port 9051 --socks-port 9050"
Start-Process -FilePath $pythonExe -ArgumentList $arguments -NoNewWindow -PassThru

# Monitorear tecla ESC para detener
Write-Host 'Presione ESC para detener el proceso.' -ForegroundColor Yellow
while ($true) {
    if ([Console]::KeyAvailable) {
        $key = [Console]::ReadKey($true)
        if ($key.Key -eq 'Escape') {
            Get-Process -Name python -ErrorAction SilentlyContinue | Stop-Process
            break
        }
    }
    Start-Sleep -Milliseconds 100
}

Write-Host 'Proceso terminado.' -ForegroundColor Green