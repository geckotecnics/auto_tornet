# tornet/main.py
import argparse
import time
import requests
from stem import Signal
from stem.control import Controller
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

def rotate_tor_ip(ctrl_port=9051, password=None):
    """
    Envía la señal NEWNYM a Tor para un nuevo circuito/IP.
    """
    try:
        with Controller.from_port(port=ctrl_port) as controller:
            if password:
                controller.authenticate(password=password)
            else:
                controller.authenticate()  # Usa CookieAuthentication si está activado
            controller.signal(Signal.NEWNYM)
            print("[DEBUG] Señal NEWNYM enviada a Tor")
            time.sleep(5)  # Espera a que el nuevo circuito se establezca
    except Exception as e:
        print(f"[DEBUG] Error al rotar IP via Tor: {e}")

def get_public_ip_via_tor(socks_port=9050, timeout=20):
    """
    Obtiene la IP pública usando el proxy SOCKS5 de Tor.
    """
    session = requests.Session()
    session.proxies = {
        'http':  f'socks5h://127.0.0.1:{socks_port}',
        'https': f'socks5h://127.0.0.1:{socks_port}'
    }
    retries = Retry(total=3, backoff_factor=1, status_forcelist=[502, 503, 504])
    session.mount('https://', HTTPAdapter(max_retries=retries))
    try:
        resp = session.get('https://httpbin.org/ip', timeout=timeout)
        resp.raise_for_status()
        ip = resp.json().get('origin', 'IP desconocida')
        print(f"[DEBUG] IP obtenida del servicio: {ip}")
        return ip
    except Exception as e:
        print(f"[DEBUG] Error al obtener IP via Tor: {e}")
        return f"Error al obtener IP via Tor: {e}"

def main():
    print("[DEBUG] Iniciando función main()")
    parser = argparse.ArgumentParser(description="Ejecuta la lógica principal de tornet")
    parser.add_argument('--interval', type=int, default=10,
                        help='Intervalo en segundos entre pings (entero positivo)')
    parser.add_argument('--count', type=int, default=0,
                        help='Número de cambios de IP (0 para indefinido)')
    parser.add_argument('--ctrl-port', type=int, default=9051,
                        help='Puerto de control de Tor')
    parser.add_argument('--socks-port', type=int, default=9050,
                        help='Puerto SOCKS de Tor')
    args = parser.parse_args()

    print(f"[DEBUG] Argumentos recibidos: interval={args.interval}, count={args.count}, "
          f"ctrl_port={args.ctrl_port}, socks_port={args.socks_port}")

    cambios = 0
    while args.count == 0 or cambios < args.count:
        cambios += 1
        print(f"[DEBUG] Iniciando ciclo #{cambios}")
        rotate_tor_ip(ctrl_port=args.ctrl_port)
        print("[DEBUG] Esperando y obteniendo IP nueva…")
        ip_publica = get_public_ip_via_tor(socks_port=args.socks_port)
        print(f"IP obtenida por Tor: {ip_publica} (Cambio #{cambios})")
        time.sleep(args.interval)

    print("Proceso terminado.")

if __name__ == "__main__":
    main()