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

# Ejecutar tornet con intervalo de 3 segundos sin límite de conteo
tornet --interval 3 --count 0
