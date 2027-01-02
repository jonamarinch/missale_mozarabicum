"""La cruz gemada de la app como polígonos: la misma silueta que lib/widgets/cruz_mozarabe.dart.

La usan generar_fuente_simbolos.py y generar_iconos_web.py. Eje y hacia abajo; los tres brazos cortos miden 1.
"""
import math

BRAZO_INFERIOR = 1.5
BOTON, BOTON_MEDIO = 0.07, 0.05


def circulo(x, y, r, n=28):
    return [(x + r * math.cos(2 * math.pi * k / n), y + r * math.sin(2 * math.pi * k / n)) for k in range(n)]


def medio_ancho(t, largo):
    return 0.125 + 0.145 * (t / largo) ** 1.8


def brazos(borde=0.0):
    """(largo, función que coloca un punto, polígono) de cada brazo; con `borde`, metido hacia dentro"""
    for k in range(4):
        largo = BRAZO_INFERIOR if k == 2 else 1.0
        dx, dy = round(math.sin(k * math.pi / 2)), -round(math.cos(k * math.pi / 2))
        punto = lambda t, w, dx=dx, dy=dy: (dx * t - dy * w, dy * t + dx * w)
        fin = largo - borde * 1.2
        lados = [(-0.05, 0.125 - borde)] + [(fin * i / 16, medio_ancho(fin * i / 16, largo) - borde) for i in range(17)]
        yield largo, punto, [punto(t, w) for t, w in lados] + [punto(t, -w) for t, w in reversed(lados)]


def piezas(boton=1.0):
    """Polígonos que, superpuestos, forman la silueta; `boton` agranda los botones para tamaños pequeños"""
    salida = []
    for largo, punto, poligono in brazos():
        salida.append(poligono)
        salida += [circulo(*punto(largo, s * medio_ancho(1, 1)), BOTON * boton) for s in (-1, 1)]
        salida.append(circulo(*punto(largo + 0.015, 0), BOTON_MEDIO * boton))
    return salida
