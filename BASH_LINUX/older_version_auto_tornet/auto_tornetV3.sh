#!/bin/bash

# Verificar que se ejecute como root
if [ "$(id -u)" -ne 0 ]; then
   echo "Este script debe ejecutarse como root"
   exit 1
fi

# Crear entorno virtual si no existe
if [ ! -d "$HOME/venv-tornet" ]; then
    python3 -m venv $HOME/venv-tornet
fi

# Activar entorno virtual
source $HOME/venv-tornet/bin/activate

# Instalar tornet si no está instalado
pip show tornet > /dev/null 2>&1 || pip install tornet

# Ejecutar tornet en segundo plano
tornet --interval 3 --count 0 &
TORNET_PID=$!

echo "Presiona ESC para detener tornet..."

# Función para detectar tecla ESC y terminar
while true; do
    # Leer un solo carácter sin necesidad de ENTER
    IFS= read -rsn1 key
    if [[ $key = $'\e' ]]; then
        echo "Tecla ESC detectada. Deteniendo..."
        kill $TORNET_PID
        wait $TORNET_PID 2>/dev/null
        exit 0
    fi
done
