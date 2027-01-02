"""Genera assets/fonts/SimbolosMisal.ttf: los símbolos que la fuente Cardo no tiene y que los PDF necesitan
(en pantalla los pone el navegador, pero un PDF solo puede usar las fuentes que lleva dentro).

Dibujos propios: ✠ con la cruz gemada de la app (tool/cruz_mozarabe.py), ♦ y ■.
Uso: py tool/generar_fuente_simbolos.py   (necesita: pip install fonttools shapely)
"""
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from shapely.geometry import Polygon
from shapely.ops import unary_union

from cruz_mozarabe import circulo, piezas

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


def cruz(cx=400, arriba=745, brazo=305):
    """La silueta de la cruz, con el hueco de la gema y los botones mayores, para que se vea bien en letra pequeña"""
    cy = arriba - brazo
    a_fuente = lambda ps: [(round(cx + x * brazo), round(cy - y * brazo)) for x, y in ps]
    pluma = TTGlyphPen(None)
    formas = [Polygon(a_fuente(p)) for p in piezas(1.25)]
    entera = unary_union(formas).difference(Polygon(a_fuente(circulo(0, 0, 0.085)))).simplify(1)
    for anillo, exterior in [(entera.exterior, True)] + [(h, False) for h in entera.interiors]:
        puntos = list(anillo.coords)[:-1]
        # Exterior, en el sentido de las agujas del reloj; el hueco, al contrario
        if anillo.is_ccw == exterior:
            puntos.reverse()
        pluma.moveTo(tuple(map(round, puntos[0])))
        for q in puntos[1:]:
            pluma.lineTo(tuple(map(round, q)))
        pluma.closePath()
    return pluma.glyph()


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
