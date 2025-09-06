#!/bin/bash

# Este script ha sido desarrollado por Geckotecnics®. Todos los derechos reservados. Libre distribución con créditos al autor. Elaborado: septiembre 2025.

# Verificar que se ejecute como root
if [ "$(id -u)" -ne 0 ]; then
   echo ""
   echo "Este script debe ejecutarse como root."
   echo "Ejecute: sudo bash <nombre_script>"
   echo ""
   exit 1
fi

# Pedir al usuario el intervalo en segundos
while true; do
    echo ""
    read -rp "Introduce el intervalo en segundos entre pings (entero positivo): " intervalo
    echo ""
    if [[ "$intervalo" =~ ^[1-9][0-9]*$ ]]; then
        break
    else
        echo "Por favor, introduce un número entero positivo válido."
        echo ""
    fi
done

# Pedir al usuario el número de veces que tornet cambiará de IP
echo "Introduce el número de veces que tornet cambiará de IP."
echo ""
echo "Para ejecución indefinida, teclee 0. Para un número determinado, escribe ese número (entero positivo)."
echo ""
while true; do
    read -rp "Número de cambios de IP (0 para indefinido): " count
    echo ""
    if [[ "$count" =~ ^[0-9]+$ ]]; then
        break
    else
        echo "Por favor, introduce un número entero, no negativo, válido."
        echo ""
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

# Ejecutar tornet en segundo plano con el intervalo y conteo indicados
tornet --interval "$intervalo" --count "$count" &
TORNET_PID=$!

if [ "$count" -eq 0 ]; then
    echo "Tornet ejecutándose indefinidamente con intervalo de $intervalo segundos."
    echo ""
    echo "Presiona ESC para detener tornet..."
else
    echo "Tornet ejecutándose con intervalo de $intervalo segundos por $count veces."
    echo ""
    echo "Presiona ESC para detener tornet antes de que termine..."
    echo ""
fi

# Función para detectar tecla ESC y terminar
while true; do
    IFS= read -rsn1 key
    if [[ $key = $'\e' ]]; then
        echo "Tecla ESC detectada. Deteniendo..."
        echo""
        kill $TORNET_PID
        wait $TORNET_PID 2>/dev/null
        exit 0
    fi

    # También salir si tornet termina (solo si count > 0)
    if ! kill -0 $TORNET_PID 2>/dev/null; then
        echo "Tornet ha terminado la ejecución."
        echo ""
        exit 0
    fi
done

# Este script ha sido desarrollado por Geckotecnics®. Todos los derechos reservados. Libre distribución con créditos al autor. Elaborado: septiembre 2025.
