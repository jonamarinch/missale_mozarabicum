"""Genera assets/fonts/SimbolosMisal.ttf: los símbolos que la fuente Cardo no tiene y que los PDF necesitan
(en pantalla los pone el navegador, pero un PDF solo puede usar las fuentes que lleva dentro).

Dibujos propios: ✠ con la misma cruz patada de los iconos, ♦ y ■.
Uso: py tool/generar_fuente_simbolos.py   (necesita fontTools: pip install fonttools)
"""
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

SALIDA = Path(__file__).resolve().parent.parent / "assets" / "fonts" / "SimbolosMisal.ttf"


def poligono(*contornos):
    pluma = TTGlyphPen(None)
    for puntos in contornos:
        # En TrueType el contorno exterior va en el sentido de las agujas del reloj
        area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(puntos, puntos[1:] + puntos[:1]))
        if area > 0:
            puntos = puntos[::-1]
        pluma.moveTo(puntos[0])
        for p in puntos[1:]:
            pluma.lineTo(p)
        pluma.closePath()
    return pluma.glyph()


def cruz(cx=400, cy=330, largo=350):
    estrecho, ancho = largo * 0.13, largo * 0.46
    puntos = []
    # Un solo contorno: los cuatro brazos, unidos en las esquinas del centro
    for dx, dy in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        px, py = dy, -dx
        puntos += [
            (cx + dx * estrecho - px * estrecho, cy + dy * estrecho - py * estrecho),
            (cx + dx * largo - px * ancho, cy + dy * largo - py * ancho),
            (cx + dx * largo * 0.92, cy + dy * largo * 0.92),
            (cx + dx * largo + px * ancho, cy + dy * largo + py * ancho),
        ]
    return poligono([(round(x), round(y)) for x, y in puntos])


def main():
    glifos = {
        ".notdef": poligono([(50, 0), (450, 0), (450, 700), (50, 700)]),
        "cruz": cruz(),
        "diamante": poligono([(300, 0), (530, 330), (300, 660), (70, 330)]),
        "cuadrado": poligono([(60, 60), (540, 60), (540, 540), (60, 540)]),
    }
    anchos = {".notdef": 500, "cruz": 800, "diamante": 600, "cuadrado": 600}
    fb = FontBuilder(1000, isTTF=True)
    fb.setupGlyphOrder(list(glifos))
    fb.setupCharacterMap({0x2720: "cruz", 0x2666: "diamante", 0x25A0: "cuadrado"})
    fb.setupGlyf(glifos)
    tabla = fb.font["glyf"]
    fb.setupHorizontalMetrics({n: (a, tabla[n].xMin) for n, a in anchos.items()})
    fb.setupHorizontalHeader(ascent=800, descent=-200)
    fb.setupNameTable({"familyName": "SimbolosMisal", "styleName": "Regular", "psName": "SimbolosMisal-Regular"})
    fb.setupOS2(sTypoAscender=800, sTypoDescender=-200, usWinAscent=800, usWinDescent=200)
    fb.setupPost()
    fb.save(SALIDA)
    print("Generada", SALIDA.name)


if __name__ == "__main__":
    main()
