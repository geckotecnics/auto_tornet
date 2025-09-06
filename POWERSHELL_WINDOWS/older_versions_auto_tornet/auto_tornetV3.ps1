# auto_tornet.ps1
# Script PowerShell para Windows que configura Tor y ejecuta Tornet con rotación de IP.
# Desarrollado por Geckotecnics®. Septiembre 2025.

# 1. Verificar permisos de administrador
function Test-IsAdmin {
    $u = [Security.Principal.WindowsIdentity]::GetCurrent()
    $p = New-Object Security.Principal.WindowsPrincipal($u)
    return $p.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
}
if (-not (Test-IsAdmin)) {
    Write-Host "Este script debe ejecutarse como administrador."
    exit 1
}

# 2. Solicitar parámetros al usuario
do {
    $intervalo = Read-Host "Introduce el intervalo en segundos entre pings (entero positivo)"
} while (-not ($intervalo -match '^[1-9]\d*$'))

do {
    $count = Read-Host "Introduce el número de cambios de IP (0 para indefinido)"
} while (-not ($count -match '^\d+$'))

# 3. Detectar Tor Expert Bundle en C:\Tor
$torDir = "C:\Tor"
$torExe = Join-Path $torDir "tor.exe"
$torrc  = Join-Path $torDir "torrc"

if (-not (Test-Path $torExe)) {
    Write-Host "ERROR: No se encontró tor.exe en $torDir."
    Write-Host "Por favor, instala el Tor Expert Bundle en C:\Tor desde:"
    Write-Host "https://dist.torproject.org/torbrowser/"
    exit 1
}

# 4. Configurar torrc
if (-not (Test-Path $torrc)) {
    New-Item -Path $torrc -ItemType File -Force | Out-Null
}
$torrcContent = Get-Content $torrc -Raw
$required = @("SocksPort 9050","ControlPort 9051","CookieAuthentication 1")
foreach ($line in $required) {
    if ($torrcContent -notmatch [regex]::Escape($line)) {
        Add-Content -Path $torrc -Value $line
    }
}

# 5. Iniciar Tor si no está corriendo
if (-not (Get-Process -Name tor -ErrorAction SilentlyContinue)) {
    Start-Process -FilePath $torExe -ArgumentList "-f `"$torrc`"" -WindowStyle Hidden
    Write-Host "Iniciando Tor con ControlPort habilitado..."
    Start-Sleep -Seconds 5
}

# 6. Verificar ControlPort activo
if (-not (Test-NetConnection -ComputerName 127.0.0.1 -Port 9051).TcpTestSucceeded) {
    Write-Host "Error: Tor no responde en ControlPort 9051."
    exit 1
}

# 7. Crear y activar entorno virtual
$venvPath = "$env:USERPROFILE\venv-tornet"
if (-not (Test-Path $venvPath)) {
    python -m venv $venvPath
}
& "$venvPath\Scripts\Activate.ps1"

# 8. Instalar dependencias Python
python -m pip install --upgrade pip
python -m pip install stem requests[socks] tornet

# 9. Ejecutar main.py local
$localMain = "$env:USERPROFILE\Desktop\auto_tornet\POWERSHELL_WINDOWS\tornet\main.py"
if (-not (Test-Path $localMain)) {
    Write-Host "No se encontró main.py en $localMain"
    exit 1
}
$proc = Start-Process -FilePath "$venvPath\Scripts\python.exe" `
    -ArgumentList "`"$localMain`" --interval $intervalo --count $count --ctrl-port 9051 --socks-port 9050" `
    -NoNewWindow -PassThru

if ($count -eq 0) {
    Write-Host "Tornet ejecutándose indefinidamente con intervalo de $intervalo segundos."
    Write-Host "Presiona ESC para detener Tornet..."
} else {
    Write-Host "Tornet ejecutándose con intervalo de $intervalo segundos por $count veces."
    Write-Host "Presiona ESC para detener Tornet antes de que termine..."
}

# 10. Detectar ESC para terminar
while (-not $proc.HasExited) {
    if ([Console]::KeyAvailable) {
        $key = [Console]::ReadKey($true)
        if ($key.Key -eq 'Escape') {
            Write-Host "Tecla ESC detectada. Deteniendo Tornet..."
            $proc.Kill()
            break
        }
    }
    Start-Sleep -Milliseconds 100
}

Write-Host "Proceso terminado."
