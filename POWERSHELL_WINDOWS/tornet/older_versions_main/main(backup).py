import argparse
import time
import requests
from stem import Signal
from stem.control import Controller
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

def rotate_tor_ip(ctrl_port=9051, password=None):
    """
    Envía la señal NEWNYM a Tor para crear un nuevo circuito/IP.
    """
    try:
        with Controller.from_port(port=ctrl_port) as controller:
            if password:
                controller.authenticate(password=password)
            else:
                controller.authenticate()
            controller.signal(Signal.NEWNYM)
            time.sleep(5)  # Esperar a que se establezca el nuevo circuito
    except Exception as e:
        print(f"Error al rotar IP via Tor: {e}")

def get_public_ip_via_tor(socks_port=9050, timeout=20):
    """
    Obtiene la IP pública usando Tor a través del proxy SOCKS5.
    """
    session = requests.Session()
    session.proxies = {
        'http':  f'socks5h://127.0.0.1:{socks_port}',
        'https': f'socks5h://127.0.0.1:{socks_port}'
    }
    retries = Retry(total=3, backoff_factor=1, status_forcelist=[502,503,504])
    session.mount('https://', HTTPAdapter(max_retries=retries))
    try:
        resp = session.get('https://httpbin.org/ip', timeout=timeout)
        resp.raise_for_status()
        return resp.json().get('origin', 'IP desconocida')
    except Exception as e:
        print(f"Error al obtener IP via Tor: {e}")
        return 'Error'

def main():
    parser = argparse.ArgumentParser(description='Rotación de IP vía Tor')
    parser.add_argument('--interval', type=int, default=10, help='Intervalo en segundos entre cambios')
    parser.add_argument('--count', type=int, default=0, help='Número de cambios de IP (0 para indefinido)')
    parser.add_argument('--ctrl-port', type=int, default=9051, help='Puerto ControlPort de Tor')
    parser.add_argument('--socks-port', type=int, default=9050, help='Puerto SOCKS de Tor')
    args = parser.parse_args()

    print('=== auto_tornet iniciado ===')
    if args.count == 0:
        print('Rotación de IP indefinida activada')
    else:
        print(f'Rotación programada para {args.count} cambios')
    print(f'Intervalo: {args.interval} segundos')
    print('-' * 60)
    print('==================  BIENVENIDOS A TORNET  ==================')
    print('-' * 60)

    cambios = 0
    while args.count == 0 or cambios < args.count:
        cambios += 1
        rotate_tor_ip(ctrl_port=args.ctrl_port)
        ip = get_public_ip_via_tor(socks_port=args.socks_port)
        print(f'[{cambios}] Nueva IP: {ip}')
        time.sleep(args.interval)

    print('-' * 40)
    print('=== Proceso terminado ===')

if __name__ == '__main__':
    main()

