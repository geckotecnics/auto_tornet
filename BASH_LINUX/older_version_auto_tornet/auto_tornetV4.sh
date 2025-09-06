#!/bin/bash

# Verificar que se ejecute como root
if [ "$(id -u)" -ne 0 ]; then
   echo "Este script debe ejecutarse como root"
   exit 1
fi

# Pedir al usuario el intervalo en segundos
while true; do
    read -rp "Introduce el intervalo en segundos entre pings (entero positivo): " intervalo
    # Validar que sea número entero positivo
    if [[ "$intervalo" =~ ^[1-9][0-9]*$ ]]; then
        break
    else
        echo "Por favor, introduce un número entero positivo válido."
    fi
done

# Crear entorno virtual si no existe
if [ ! -d "$HOME/venv-tornet" ]; then
    python3 -m venv $HOME/venv-tornet
fi

# Activar entorno virtual
source $HOME/venv-tornet/bin/activate

# Instalar tornet si no está instalado
pip show tornet > /dev/null 2>&1 || pip install tornet

# Ejecutar tornet en segundo plano con el intervalo indicado
tornet --interval "$intervalo" --count 0 &
TORNET_PID=$!

echo "Tornet ejecutándose con intervalo de $intervalo segundos."
echo "Presiona ESC para detener tornet..."

# Función para detectar tecla ESC y terminar
while true; do
    IFS= read -rsn1 key
    if [[ $key = $'\e' ]]; then
        echo "Tecla ESC detectada. Deteniendo..."
        kill $TORNET_PID
        wait $TORNET_PID 2>/dev/null
        exit 0
    fi
done

