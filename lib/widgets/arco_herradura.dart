import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/widgets/cruz_mozarabe.dart';

/// Arco de herradura, como los de las iglesias mozárabes (Escalada, Peñalba): las dovelas descansan en el
/// cimacio, y debajo van el capitel, el fuste y la basa, dentro de su alfiz y con la cruz en el centro.
/// Es el dibujo de la portada.
class ArcoHerradura extends StatelessWidget {
  final double alto;

  const ArcoHerradura({super.key, this.alto = 190});

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox(
        height: alto,
        width: alto * _PintorArco.ancho / _PintorArco.altura,
        child: CustomPaint(painter: _PintorArco(oscuro: oscuro)),
      ),
    );
  }
}

class _PintorArco extends CustomPainter {
  final bool oscuro;

  _PintorArco({required this.oscuro});

  // Medidas con el radio exterior del arco igual a 100 y el centro del arco en (0, 0)
  static const ancho = 236.0, altura = 262.0;
  static const _fuera = 100.0, _dentro = 68.0;
  static const _arriba = -116.0; // borde superior del alfiz
  static const _apoyo = 38.0; // donde el arco descansa en el cimacio
  static const _suelo = _arriba + altura - 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rojo = oscuro ? const Color(0xFFB64C48) : const Color(0xFFA5352F);
    final crema = oscuro ? const Color(0xFFD9C6A5) : const Color(0xFFF3E4C8);
    final piedra = oscuro ? const Color(0xFFB9A585) : const Color(0xFFE3CFAA);
    final muro = oscuro ? const Color(0xFF3A302A) : const Color(0xFFFAF3E6);
    final linea = oscuro ? const Color(0xFF241C18) : const Color(0xFF8C6A3F);
    final oro = oscuro ? const Color(0xFFD9A94E) : const Color(0xFF9C6B1E);

    canvas.save();
    canvas.scale(size.height / altura);
    canvas.translate(ancho / 2, -_arriba);

    final trazo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round
      ..color = linea;
    void pieza(Path p, Color color) {
      canvas.drawPath(p, Paint()..color = color);
      canvas.drawPath(p, trazo);
    }

    // Alfiz: el recuadro del arco, con su moldura
    const alfiz = Rect.fromLTRB(-112, _arriba + 1, 112, _apoyo);
    final hueco = Path()
      ..moveTo(-_fuera, _apoyo)
      ..lineTo(-_fuera, 0)
      ..arcTo(Rect.fromCircle(center: Offset.zero, radius: _fuera), math.pi, math.pi, false)
      ..lineTo(_fuera, _apoyo)
      ..close();
    canvas.drawPath(Path.combine(PathOperation.difference, Path()..addRect(alfiz), hueco), Paint()..color = muro);
    for (final r in [alfiz, alfiz.deflate(5)]) {
      canvas.drawPath(
          Path()
            ..moveTo(r.left, _apoyo)
            ..lineTo(r.left, r.top)
            ..lineTo(r.right, r.top)
            ..lineTo(r.right, _apoyo),
          trazo);
    }
    // Una roseta visigoda en cada enjuta
    for (final lado in [-1, 1]) {
      final c = Offset(lado * 89.0, _arriba + 25);
      canvas.drawCircle(c, 10, trazo);
      for (var k = 0; k < 6; k++) {
        final a = k * math.pi / 3;
        final punta = c + Offset(math.cos(a), math.sin(a)) * 10;
        final medio = c + Offset(math.cos(a), math.sin(a)) * 5;
        final n = Offset(-math.sin(a), math.cos(a)) * 4;
        canvas.drawPath(
            Path()
              ..moveTo(c.dx, c.dy)
              ..quadraticBezierTo((medio + n).dx, (medio + n).dy, punta.dx, punta.dy)
              ..quadraticBezierTo((medio - n).dx, (medio - n).dy, c.dx, c.dy),
            Paint()..color = oro.withValues(alpha: 0.75));
      }
    }

    // El arco: por dentro sigue la circunferencia hasta el cimacio (eso lo hace de herradura) y por fuera baja recto
    final angulo = math.asin(_apoyo / _dentro);
    final pie = _dentro * math.cos(angulo);
    final arco = Path()
      ..moveTo(-_fuera, _apoyo)
      ..lineTo(-_fuera, 0)
      ..arcTo(Rect.fromCircle(center: Offset.zero, radius: _fuera), math.pi, math.pi, false)
      ..lineTo(_fuera, _apoyo)
      ..lineTo(pie, _apoyo)
      ..arcTo(Rect.fromCircle(center: Offset.zero, radius: _dentro), angulo, -(math.pi + 2 * angulo), false)
      ..close();
    canvas.save();
    canvas.clipPath(arco);
    canvas.drawPath(arco, Paint()..color = crema);
    // Dovelas en abanico desde el centro, con la clave en rojo; la primera de cada lado es el salmer, que asienta plano
    const dovelas = 17;
    const abre = 0.33;
    const desde = math.pi - abre, paso = (math.pi + 2 * abre) / dovelas;
    Offset radio(double a) => Offset(math.cos(a), math.sin(a)) * 220;
    for (var i = 0; i < dovelas; i++) {
      // El salmer llega hasta el apoyo, aunque quede por debajo del último radio
      final a = desde + paso * i - (i == 0 ? 0.8 : 0), b = desde + paso * (i + 1) + (i == dovelas - 1 ? 0.8 : 0);
      final cuna = Path()..addPolygon([Offset.zero, radio(a), radio(b)], true);
      canvas.drawPath(cuna, Paint()..color = i.isEven ? rojo : crema);
      canvas.drawPath(cuna, trazo);
    }
    canvas.restore();
    canvas.drawPath(arco, trazo);

    // Los apoyos, centrados bajo el pie del arco
    final eje = (pie + _fuera) / 2, medio = (_fuera - pie) / 2;
    for (final lado in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(lado * eje, _apoyo);
      Path simetrico(List<(double, double)> derecha) => Path()
        ..addPolygon([
          for (final (x, y) in derecha) Offset(x, y),
          for (final (x, y) in derecha.reversed) Offset(-x, y),
        ], true);
      // Cimacio: la losa, que por fuera recoge también el alfiz, y la nacela
      final losa = [lado * (-medio - 4), lado * (115 - eje)]..sort();
      pieza(Path()..addRect(Rect.fromLTRB(losa[0], 0, losa[1], 6)), piedra);
      pieza(simetrico([(medio + 3, 6), (medio, 9), (medio - 4, 12), (medio - 5, 15)]), piedra);
      // Capitel, con dos filas de hojas
      const y0 = 15.0, y1 = 39.0;
      final capitel = Path()
        ..moveTo(-medio + 5, y0)
        ..lineTo(medio - 5, y0)
        ..quadraticBezierTo(medio - 8, y0 + 15, 11, y1)
        ..lineTo(-11, y1)
        ..quadraticBezierTo(-medio + 8, y0 + 15, -medio + 5, y0)
        ..close();
      pieza(capitel, crema);
      canvas.save();
      canvas.clipPath(capitel);
      for (final (y, alto, xs) in [
        (y1 - 9, 14.0, [-12.0, 0.0, 12.0]),
        (y1 + 0.5, 13.0, [-7.0, 7.0])
      ]) {
        for (final x in xs) {
          pieza(
              Path()
                ..moveTo(x - 6, y)
                ..quadraticBezierTo(x - 6, y - alto * 0.7, x, y - alto)
                ..quadraticBezierTo(x + 6, y - alto * 0.7, x + 6, y)
                ..close(),
              piedra);
          canvas.drawLine(Offset(x, y), Offset(x, y - alto * 0.65), trazo);
        }
      }
      canvas.restore();
      canvas.drawPath(capitel, trazo);
      // Collarino, fuste, basa y plinto
      const pieY = _suelo - _apoyo;
      pieza(simetrico([(10, y1 + 4), (11, pieY - 15)]), crema);
      pieza(Path()..addRRect(RRect.fromLTRBR(-12.5, y1, 12.5, y1 + 4, const Radius.circular(2))), piedra);
      pieza(Path()..addRRect(RRect.fromLTRBR(-13, pieY - 17, 13, pieY - 12.5, const Radius.circular(2.2))), piedra);
      pieza(Path()..addRRect(RRect.fromLTRBR(-16, pieY - 12.5, 16, pieY - 7, const Radius.circular(2.7))), piedra);
      pieza(Path()..addRect(const Rect.fromLTRB(-19, pieY - 7, 19, pieY)), piedra);
      canvas.restore();
    }

    pintarCruzMozarabe(canvas, const Offset(0, 2), 40, oro, gema: rojo, letras: true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorArco anterior) => anterior.oscuro != oscuro;
}
