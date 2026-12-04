"""Genera evidencias deterministas usando únicamente la biblioteca estándar."""
import struct
import sys
import zlib
from pathlib import Path

def crear(base):
    def guardar(nombre, datos):
        destino = base / nombre
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_bytes(datos.encode() if isinstance(datos, str) else datos)

    parte = "equipo=EQUIPO-07\nincidencia=INC-204\nestado=definitivo\nlote=MR-417\n"
    guardar("partes/.turno/cierre.txt", parte)
    guardar("partes/borrador.txt", parte.replace("definitivo", "borrador"))
    guardar("partes/anterior.txt", parte.replace("INC-204", "INC-203"))
    guardar("partes/.indice", "Inventario del archivo\n")
    guardar("partes/pendiente", "")
    guardar("dominios.txt", "archivo.aula.test\ncorreo.aula.test\narchivo.aula.test\ndns.aula.test\narchivo.aula.test\n")
    guardar("actividad.log", "".join(f"16:{minuto:02d} evento={evento}\n" for minuto, evento in enumerate(
        ["inicio", "inventario", "revision", "recepcion", "cierre", "publicacion"], 10)))
    def chunk(tipo, datos):
        return struct.pack(">I", len(datos)) + tipo + datos + struct.pack(">I", zlib.crc32(tipo + datos))
    imagen = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 1, 1, 8, 2, 0, 0, 0))
              + chunk(b"IDAT", zlib.compress(b"\0\x12\x40\x80")) + chunk(b"IEND", b""))
    guardar("muestras/foto.txt", imagen)
    guardar("muestras/volcado.bin", b"\x00" * 64 + b"\0LOTE=MR-417\0" + bytes(range(32)))
    guardar("muestras/nota", "Documento de control del archivo.\n")
    pdf = bytearray(b"%PDF-1.4\n")
    offsets = []
    for numero, objeto in enumerate([b"<< /Type /Catalog /Pages 2 0 R >>", b"<< /Type /Pages /Count 1 /Kids [3 0 R] >>",
                                     b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 300] /Resources << >> >>"], 1):
        offsets.append(len(pdf))
        pdf.extend(f"{numero} 0 obj\n".encode() + objeto + b"\nendobj\n")
    principio = len(pdf)
    pdf.extend(b"xref\n0 4\n0000000000 65535 f \n")
    for pos in offsets:
        pdf.extend(f"{pos:010} 00000 n \n".encode())
    pdf.extend(f"trailer\n<< /Size 4 /Root 1 0 R >>\nstartxref\n{principio}\n%%EOF\n".encode())
    guardar("documentos/INFORME.PDF", pdf)
    guardar("wifi/iwconfig.txt", 'wlan0   IEEE 802.11  ESSID:"Muralla-Aula"\n        Mode:Managed  Access Point: 02:24:04:00:00:07\n')
    guardar("wifi/iw-link.txt", "Connected to 02:24:04:00:00:07 (on wlan0)\n\tSSID: Muralla-Aula\n\tfreq: 2412\n")

if __name__ == "__main__":
    crear(Path(sys.argv[1]))
