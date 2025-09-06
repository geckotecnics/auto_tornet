import argparse
import time
import requests
import tornet
from stem import Signal
from stem.control import Controller
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry
import importlib.metadata

def create_tor_session(socks_port: int, retries: int = 3) -> requests.Session:
    session = requests.Session()
    proxy = f'socks5h://127.0.0.1:{socks_port}'
    session.proxies.update({'http': proxy, 'https': proxy})
    adapter = HTTPAdapter(max_retries=Retry(total=retries, backoff_factor=1,
                                            status_forcelist=[502,503,504]))
    session.mount('http://', adapter)
    session.mount('https://', adapter)
    return session

def rotate_tor_ip(ctrl_port: int = 9051, password: str = None) -> None:
    with Controller.from_port(port=ctrl_port) as ctl:
        ctl.authenticate(password=password) if password else ctl.authenticate()
        ctl.signal(Signal.NEWNYM)
    time.sleep(3)

def get_public_ip(socks_port: int) -> str:
    session = create_tor_session(socks_port)
    try:
        resp = session.get('https://httpbin.org/ip', timeout=10)
        resp.raise_for_status()
        return resp.json().get('origin', 'IP desconocida')
    except Exception as e:
        return f"Error: {e}"
    finally:
        session.close()

def main():
    parser = argparse.ArgumentParser(description='Rotación de IP vía Tor')
    parser.add_argument('--interval',  type=int, default=10, help='Segundos entre cambios de IP')
    parser.add_argument('--count',     type=int, default=0,  help='Número de cambios (0=infinito)')
    parser.add_argument('--ctrl-port', type=int, default=9051, help='Puerto ControlPort')
    parser.add_argument('--socks-port',type=int, default=9050, help='Puerto SOCKS5')
    args = parser.parse_args()

    try:
        version = importlib.metadata.version('tornet')
    except importlib.metadata.PackageNotFoundError:
        version = 'desconocida'

    print('=== auto_tornet iniciado ===')
    print(f'Tornet versión: {version}')
    mode = 'indefinida' if args.count == 0 else f'{args.count} cambios'
    print(f'Rotación: {mode} | Intervalo: {args.interval}s')
    print('-' * 40)
    print(f'Bienvenidos a Tornet (v{version}):')
    print('-' * 40)

    cambios = 0
    current_ip = get_public_ip(args.socks_port)
    print(f'[0] IP inicial: {current_ip}')

    while args.count == 0 or cambios < args.count:
        cambios += 1
        rotate_tor_ip(ctrl_port=args.ctrl_port)

        new_ip = get_public_ip(args.socks_port)
        if new_ip == current_ip:
            print(f'[{cambios}] IP sin cambio: {new_ip}')
        else:
            current_ip = new_ip
            print(f'[{cambios}] Nueva IP: {current_ip}')

        time.sleep(args.interval)

    print('-' * 40)
    print('=== Proceso terminado. Presione ESC para salir ===')

if __name__ == '__main__':
    main()
