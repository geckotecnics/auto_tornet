# tornet/main.py
# Script principal de tornet, recibe argumentos desde la línea de comandos
import argparse

def main():
    # Define los argumentos esperados
    parser = argparse.ArgumentParser(description="Ejecuta la lógica principal de tornet")
    parser.add_argument('--interval', type=int, default=10, help='Intervalo en segundos entre pings (entero positivo)')
    parser.add_argument('--count', type=int, default=0, help='Número de cambios de IP (0 para indefinido)')
    args = parser.parse_args()

    print(f"Tornet ejecutándose con intervalo: {args.interval} segundos y número de cambios: {args.count}")

    # Lógica principal simulada (reemplaza esto por tu código real)
    import time
    cambios = 0
    while args.count == 0 or cambios < args.count:
        print(f"Ping! Cambio de IP simulado #{cambios+1}")
        time.sleep(args.interval)
        cambios += 1
    print("Proceso terminado.")

# Si se ejecuta directamente, llama a main()
if __name__ == "__main__":
    main()
