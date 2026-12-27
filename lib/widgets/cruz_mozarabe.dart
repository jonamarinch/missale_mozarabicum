import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Cruz de la tradición hispana, como las visigodas de Guarrazar y la mozárabe de Peñalba: brazos finos que se
/// abren en curva y acaban en dos botones, el inferior más largo, y un medallón en el centro.
/// La misma forma está en tool/cruz_mozarabe.py, que hace la letra ✠ (SimbolosMisal) y los iconos.

/// Fuente en la que ✠ es esta cruz
const fuenteCruz = 'SimbolosMisal';

/// Lo que mide el brazo inferior si los otros tres miden 1
const brazoInferior = 1.32;

/// Contorno de los cuatro brazos y los botones; [brazo] es el largo de los tres cortos
Path cruzMozarabe(Offset centro, double brazo) {
  var cruz = Path();
  for (var k = 0; k < 4; k++) {
    final largo = k == 2 ? brazoInferior : 1.0;
    // Dirección del brazo (arriba, derecha, abajo, izquierda) y su perpendicular
    final d = Offset(math.sin(k * math.pi / 2), -math.cos(k * math.pi / 2));
    final n = Offset(-d.dy, d.dx);
    Offset punto(double t, double w) => centro + (d * t + n * w) * brazo;
    final lados = [
      for (var i = 0; i <= 16; i++) (t: largo * i / 16, w: 0.075 + 0.155 * math.pow(i / 16, 2.4).toDouble()),
    ];
    final extremo = punto(largo * 1.045, 0);
    final fin = punto(largo, -lados.last.w);
    final p = Path()..addPolygon([for (final l in lados) punto(l.t, l.w)], false);
    p.quadraticBezierTo(extremo.dx, extremo.dy, fin.dx, fin.dy);
    for (final l in lados.reversed) {
      final q = punto(l.t, -l.w);
      p.lineTo(q.dx, q.dy);
    }
    p.close();
    cruz = k == 0 ? p : Path.combine(PathOperation.union, cruz, p);
    for (final lado in [-1, 1]) {
      final boton = Path()..addOval(Rect.fromCircle(center: punto(largo, lado * lados.last.w), radius: brazo * 0.07));
      cruz = Path.combine(PathOperation.union, cruz, boton);
    }
  }
  return Path.combine(PathOperation.union, cruz, Path()..addOval(Rect.fromCircle(center: centro, radius: brazo * 0.2)));
}

/// Dibuja la cruz con su medallón; con [letras], también el alfa y la omega que cuelgan de los brazos
void pintarCruzMozarabe(Canvas canvas, Offset centro, double brazo, Color color,
    {required Color gema, bool letras = false}) {
  canvas.drawPath(cruzMozarabe(centro, brazo), Paint()..color = color);
  canvas.drawCircle(centro, brazo * 0.125, Paint()..color = gema);
  canvas.drawCircle(centro, brazo * 0.06, Paint()..color = color);
  if (!letras) return;
  for (final (lado, letra) in [(-1, 'Α'), (1, 'ω')]) {
    final x = centro.dx + lado * brazo * 0.68;
    final arriba = centro.dy + brazo * 0.12, abajo = centro.dy + brazo * 0.42;
    canvas.drawLine(
        Offset(x, arriba),
        Offset(x, abajo),
        Paint()
          ..color = color
          ..strokeWidth = brazo * 0.03);
    final t = TextPainter(
      text: TextSpan(
          text: letra,
          style: TextStyle(
              fontFamily: 'Cardo', fontSize: brazo * 0.5, height: 1, fontWeight: FontWeight.w700, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    // La omega, minúscula, tiene más hueco encima
    t.paint(canvas, Offset(x - t.width / 2, abajo - t.height * (letra == 'ω' ? 0.36 : 0.2)));
  }
}
