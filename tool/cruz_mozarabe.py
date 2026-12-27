"""La cruz hispana de la app como polígonos: la misma forma que lib/widgets/cruz_mozarabe.dart.

La usan generar_fuente_simbolos.py y generar_iconos_web.py. Eje y hacia abajo; los tres brazos cortos miden 1.
"""
import math

BRAZO_INFERIOR = 1.32
MEDALLON, GEMA, PUNTO, BOTON = 0.2, 0.125, 0.06, 0.07


def circulo(x, y, r, n=28):
    return [(x + r * math.cos(2 * math.pi * k / n), y + r * math.sin(2 * math.pi * k / n)) for k in range(n)]


def piezas(grosor=1.0):
    """Polígonos que, superpuestos, forman la cruz sin la gema; `grosor` la refuerza para tamaños pequeños"""
    salida = [circulo(0, 0, MEDALLON * grosor)]
    for k in range(4):
        largo = BRAZO_INFERIOR if k == 2 else 1.0
        dx, dy = round(math.sin(k * math.pi / 2)), -round(math.cos(k * math.pi / 2))
        punto = lambda t, w: (dx * t - dy * w, dy * t + dx * w)
        lados = [(largo * i / 16, (0.075 + 0.155 * (i / 16) ** 2.4) * grosor) for i in range(17)]
        w = lados[-1][1]
        # El extremo, algo abombado
        curva = [(largo * (1 + 0.045 * 2 * u * (1 - u)), w * (1 - 2 * u)) for u in (0.25, 0.5, 0.75)]
        salida.append([punto(t, a) for t, a in lados + curva] + [punto(t, -a) for t, a in reversed(lados)])
        salida += [circulo(*punto(largo, s * w), BOTON * grosor) for s in (-1, 1)]
    return salida
