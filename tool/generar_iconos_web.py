"""Genera los iconos de la versión web (PWA): la cruz gemada sobre fondo crema, como en la portada.

Uso: py tool/generar_iconos_web.py   (necesita PyMuPDF: pip install pymupdf)
"""
from pathlib import Path

import fitz

from cruz_mozarabe import BRAZO_INFERIOR, brazos, circulo, piezas

WEB = Path(__file__).resolve().parent.parent / "web"
CREMA = (0xFD / 255, 0xFB / 255, 0xF7 / 255)
ROJO = (0xB2 / 255, 0x41 / 255, 0x2F / 255)
ORO = (0xD6 / 255, 0xA1 / 255, 0x3C / 255)
AZUL = (0x27 / 255, 0x46 / 255, 0x6F / 255)
TINTA = (0x2E / 255, 0x20 / 255, 0x19 / 255)


def icono(lado, escala):
    """La cruz centrada; `escala` es la fracción del lado que ocupa de alto (menor en los maskable)."""
    doc = fitz.open()
    pagina = doc.new_page(width=lado, height=lado)
    pagina.draw_rect(pagina.rect, color=None, fill=CREMA)
    brazo = lado * escala / (1 + BRAZO_INFERIOR)
    cx, cy = lado / 2, lado * (1 - escala) / 2 + brazo
    formas = [(p, TINTA, 0.05) for p in piezas()] + [(p, ORO, 0) for p in piezas()]
    formas += [(p, AZUL, 0) for _, _, p in brazos(0.06)]
    gemas = [(0, 0, 0.11)] + [(*punto(largo - 0.22, 0), 0.08) for largo, punto, _ in brazos()]
    for x, y, r in gemas:
        formas += [(circulo(x, y, r), ORO, 0), (circulo(x, y, r * 0.64), ROJO, 0)]
    for puntos, color, borde in formas:
        pagina.draw_polyline([(cx + x * brazo, cy + y * brazo) for x, y in puntos], color=color if borde else None,
                             width=borde * brazo, lineJoin=1, fill=color, closePath=True)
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
