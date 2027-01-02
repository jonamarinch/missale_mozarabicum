import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Trenzas y lazos de los códices mozárabes, dibujados con trazos: cada hebra pasa por encima de una y por debajo de otra.

/// Una hebra: el contorno primero y el color encima. El color sigue un poco más que el contorno, para que no se
/// note la junta con el tramo siguiente.
void _hebra(
    Canvas canvas, Path Function(double margen) tramo, double grosor, Color color, Color contorno, double linea) {
  Paint trazo(double ancho, Color c) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = ancho
    ..strokeJoin = StrokeJoin.round
    ..color = c;
  canvas.drawPath(tramo(0), trazo(grosor + 2 * linea, contorno));
  canvas.drawPath(tramo(0.09), trazo(grosor, color));
}

/// Trenza de dos o tres hebras a lo largo de una línea. [punto] da el sitio a una distancia s (de 0 a 1) del
/// principio y con una separación del eje; [ondas] son las vueltas completas de cada hebra.
void pintarTrenza(
  Canvas canvas, {
  required Offset Function(double s, double separacion) punto,
  required double amplitud,
  required double ondas,
  required double grosor,
  required Color color,
  required Color contorno,
  required double linea,
  int hebras = 2,
}) {
  // Tramos de un cuarto de vuelta: en cada uno la hebra va entera por encima o por debajo
  final fin = ondas * 2 * math.pi;
  for (final encima in [false, true]) {
    for (var h = 0; h < hebras; h++) {
      final fase = h * 2 * math.pi / hebras;
      // Con dos hebras se cruzan en el eje; con tres, a los lados
      final corte = hebras == 2 ? math.pi / 2 : 0.0;
      final largo = hebras == 2 ? math.pi : math.pi / 2;
      for (var k = ((fase - corte) / largo).floor(); corte + k * largo < fin + fase; k++) {
        if (k.isEven == (hebras == 2) ? !encima : encima) continue;
        final a = math.max(corte + k * largo - 0.04, fase), b = math.min(corte + (k + 1) * largo + 0.04, fin + fase);
        if (b <= a) continue;
        Path tramo(double margen) {
          final p = Path();
          for (var i = 0; i <= 12; i++) {
            final u = a - margen + (b - a + 2 * margen) * i / 12;
            final q = punto((u - fase) / fin, amplitud * math.sin(u));
            i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
          }
          return p;
        }

        _hebra(canvas, tramo, grosor, color, contorno, linea);
      }
    }
  }
}

/// Nudo cerrado de una sola cinta, para los capiteles; [punto] coloca cada sitio del nudo (x e y de -1 a 1)
void pintarNudo(
  Canvas canvas, {
  required Offset Function(double x, double y) punto,
  required double grosor,
  required Color color,
  required Color contorno,
  required double linea,
}) {
  const n = 240;
  Offset nudo(double t) => punto(math.sin(2 * t), math.sin(3 * t + math.pi / 2));
  Path tramo(double a, double b, int pasos) {
    final p = Path()..moveTo(nudo(a).dx, nudo(a).dy);
    for (var i = 1; i <= pasos; i++) {
      final q = nudo(a + (b - a) * i / pasos);
      p.lineTo(q.dx, q.dy);
    }
    return p;
  }

  _hebra(canvas, (_) => tramo(0, 2 * math.pi, n)..close(), grosor, color, contorno, linea);
  // Dónde se cruza la cinta consigo misma; por orden de recorrido, una vez por encima y otra por debajo
  final v = [for (var i = 0; i < n; i++) nudo((i + 0.37) * 2 * math.pi / n)];
  final cruces = <double>[];
  double cruz(Offset a, Offset b) => a.dx * b.dy - a.dy * b.dx;
  for (var i = 0; i < n; i++) {
    for (var j = i + 2; j < n; j++) {
      if (i == 0 && j == n - 1) continue;
      final r = v[(i + 1) % n] - v[i], s = v[(j + 1) % n] - v[j], d = v[j] - v[i];
      final den = cruz(r, s);
      if (den.abs() < 1e-9) continue;
      final t = cruz(d, s) / den, u = cruz(d, r) / den;
      if (t < 0 || t >= 1 || u < 0 || u >= 1) continue;
      cruces.addAll([(i + 0.37 + t) * 2 * math.pi / n, (j + 0.37 + u) * 2 * math.pi / n]);
    }
  }
  cruces.sort();
  for (var i = 0; i < cruces.length; i += 2) {
    _hebra(
        canvas, (m) => tramo(cruces[i] - 0.17 - m / 3, cruces[i] + 0.17 + m / 3, 10), grosor, color, contorno, linea);
  }
}
