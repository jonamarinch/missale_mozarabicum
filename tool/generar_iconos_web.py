"""Genera los iconos de la versión web (PWA): la cruz hispana, roja sobre fondo crema, como en la portada.

Uso: py tool/generar_iconos_web.py   (necesita PyMuPDF: pip install pymupdf)
"""
from pathlib import Path

import fitz

from cruz_mozarabe import BRAZO_INFERIOR, GEMA, PUNTO, circulo, piezas

WEB = Path(__file__).resolve().parent.parent / "web"
CREMA = (0xFD / 255, 0xFB / 255, 0xF7 / 255)
ROJO = (0xA5 / 255, 0x35 / 255, 0x2F / 255)
ORO = (0xE8 / 255, 0xC0 / 255, 0x6A / 255)


def icono(lado, escala):
    """La cruz centrada; `escala` es la fracción del lado que ocupa de alto (menor en los maskable)."""
    doc = fitz.open()
    pagina = doc.new_page(width=lado, height=lado)
    pagina.draw_rect(pagina.rect, color=None, fill=CREMA)
    brazo = lado * escala / (1 + BRAZO_INFERIOR)
    cx, cy = lado / 2, lado * (1 - escala) / 2 + brazo
    for puntos, color in [(p, ROJO) for p in piezas(1.12)] + [(circulo(0, 0, GEMA), ORO), (circulo(0, 0, PUNTO), ROJO)]:
        pagina.draw_polyline([(cx + x * brazo, cy + y * brazo) for x, y in puntos], color=None, fill=color, closePath=True)
    return pagina.get_pixmap(alpha=False)


def main():
    salidas = {
        WEB / "icons" / "Icon-192.png": (192, 0.78),
        WEB / "icons" / "Icon-512.png": (512, 0.78),
        WEB / "icons" / "Icon-maskable-192.png": (192, 0.56),
        WEB / "icons" / "Icon-maskable-512.png": (512, 0.56),
        WEB / "favicon.png": (64, 0.86),
    }
    for ruta, (lado, escala) in salidas.items():
        icono(lado, escala).save(ruta)
        print("Generado", ruta.relative_to(WEB.parent))


if __name__ == "__main__":
    main()
