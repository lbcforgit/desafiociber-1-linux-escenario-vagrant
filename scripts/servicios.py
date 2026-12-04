"""HTTP de evidencias, registro WHOIS ficticio y extremos UDP/TCP de prácticas."""
import argparse
import socketserver
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

class Web(BaseHTTPRequestHandler):
    def responder(self, cuerpo):
        if self.path == "/parte":
            self.send_response(302)
            self.send_header("Location", "/archivo/cierre.txt")
            datos = b""
        elif self.path == "/archivo/cierre.txt":
            datos = self.server.documento.read_bytes()
            self.send_response(200)
        else:
            self.send_error(404)
            return
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(datos)))
        self.end_headers()
        if cuerpo:
            self.wfile.write(datos)

    def do_GET(self):
        self.responder(True)

    def do_HEAD(self):
        self.responder(False)

class Registro(socketserver.StreamRequestHandler):
    def handle(self):
        consulta = self.rfile.readline(512).strip().lower()
        salida = b"domain: archivo.aula.test\norganisation: Archivo Muralla\ncontact: archivo@aula.test\n"
        self.wfile.write(salida if consulta == b"archivo.aula.test" else b"No match\n")

class Eco(socketserver.BaseRequestHandler):
    def handle(self):
        datos, canal = self.request
        canal.sendto(datos[:128], self.client_address)

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("ip")
    p.add_argument("documento", type=Path)
    p.add_argument("--registro", action="store_true")
    args = p.parse_args()
    web = ThreadingHTTPServer((args.ip, 8080), Web)
    web.documento = args.documento
    servidores = [socketserver.UDPServer((args.ip, 8080), Eco), socketserver.UDPServer((args.ip, 8081), Eco)]
    if args.registro:
        socketserver.ThreadingTCPServer.allow_reuse_address = True
        servidores.append(socketserver.ThreadingTCPServer((args.ip, 43), Registro))
    for servidor in servidores:
        threading.Thread(target=servidor.serve_forever, daemon=True).start()
    web.serve_forever()
