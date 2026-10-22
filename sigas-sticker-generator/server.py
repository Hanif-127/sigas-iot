#!/usr/bin/env python3
"""
SIGAS Sticker Generator - Local Web Server Runner
Menjalankan local web server dan membuka browser otomatis.
"""

import http.server
import socketserver
import webbrowser
import os
import sys

PORT = 8080
DIRECTORY = os.path.dirname(os.path.abspath(__file__))

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)

def main():
    os.chdir(DIRECTORY)
    url = f"http://localhost:{PORT}/index.html"
    print("=" * 60)
    print("  SIGAS - QR Code & Pairing PIN Sticker Generator (Web)")
    print("=" * 60)
    print(f" [OK] Direktori Web : {DIRECTORY}")
    print(f" [OK] URL Server    : {url}")
    print(" Tekan CTRL+C di terminal ini untuk mematikan server.")
    print("=" * 60)

    # Buka browser otomatis
    try:
        webbrowser.open(url)
    except Exception as e:
        print(f" Silakan buka manual URL: {url}")

    with socketserver.TCPServer(("", PORT), Handler) as httpd:
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\n [!] Server dimatikan.")
            sys.exit(0)

if __name__ == "__main__":
    main()
