import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/widgets/cruz_mozarabe.dart';
import 'package:missale_mozarabicum/widgets/lazo_mozarabe.dart';

/// Arco de herradura como los que enmarcan las páginas de los códices mozárabes, según el modelo del usuario
/// (2/1/2027): rosca trenzada entre dos filetes de oro, capiteles de lazo, columnas azules y la cruz gemada.
/// Es el dibujo de la portada.
class ArcoHerradura extends StatelessWidget {
  final double alto;

  const ArcoHerradura({super.key, this.alto = 240});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: alto,
          width: alto * _PintorArco.ancho / _PintorArco.altura,
          child: CustomPaint(painter: _PintorArco(ColoresMozarabes.de(context))),
        ),
      );
}

class _PintorArco extends CustomPainter {
  final ColoresMozarabes c;

  _PintorArco(this.c);

  // Medidas con el radio exterior del arco igual a 100 y el centro del arco en (0, 0)
  static const ancho = 204.0, altura = 272.0;
  static const _radios = [100.0, 93.0, 77.5, 71.0]; // filete, trenza, filete
  static const _apoyo = 46.0; // donde el arco descansa en el cimacio
  static const _suelo = altura - 102;

  @override
  void paint(Canvas canvas, Size size) {
    final escala = size.height / altura;
    canvas.save();
    canvas.scale(escala);
    canvas.translate(ancho / 2, 101);

    final linea = math.max(1.1, 0.7 / escala);
    final trazo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = linea
      ..strokeJoin = StrokeJoin.round
      ..color = c.tinta;
    void pieza(Path p, Color color) {
      canvas.drawPath(p, Paint()..color = color);
      canvas.drawPath(p, trazo);
    }

    void caja(double x, double y0, double y1, Color color, [double redondeo = 0]) =>
        pieza(Path()..addRRect(RRect.fromLTRBR(-x, y0, x, y1, Radius.circular(redondeo))), color);

    // La rosca sigue la circunferencia por debajo del centro, por dentro y por fuera: eso la hace de herradura
    Path banda(double fuera, double dentro) {
      final a = math.asin(_apoyo / fuera), b = math.asin(_apoyo / dentro);
      return Path()
        ..addArc(Rect.fromCircle(center: Offset.zero, radius: fuera), math.pi - a, math.pi + 2 * a)
        ..lineTo(dentro * math.cos(b), _apoyo)
        ..arcTo(Rect.fromCircle(center: Offset.zero, radius: dentro), b, -(math.pi + 2 * b), false)
        ..close();
    }

    pieza(banda(_radios[0], _radios[3]), c.oro);
    final centro = banda(_radios[1], _radios[2]);
    canvas.drawPath(centro, Paint()..color = c.purpura);
    canvas.save();
    canvas.clipPath(centro);
    final medio = (_radios[1] + _radios[2]) / 2;
    const abre = 0.62;
    pintarTrenza(canvas, punto: (s, w) {
      final a = math.pi - abre + s * (math.pi + 2 * abre);
      return Offset(math.cos(a), math.sin(a)) * (medio + w);
    }, amplitud: 4.9, ondas: 12, hebras: 3, grosor: 2.5, color: c.purpuraClaro, contorno: c.tinta, linea: linea * 0.6);
    canvas.restore();
    canvas.drawPath(centro, trazo);

    for (final lado in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(lado * 75, _apoyo);
      // Capitel de lazo
      pieza(
          Path()
            ..moveTo(-15, 6)
            ..lineTo(15, 6)
            ..quadraticBezierTo(17, 18, 11, 30)
            ..lineTo(-11, 30)
            ..quadraticBezierTo(-17, 18, -15, 6)
            ..close(),
          c.purpura);
      pintarNudo(canvas,
          punto: (x, y) => Offset(x * (14.5 - 1.8 * y), 18 + y * 9),
          grosor: 2.7,
          color: c.oro,
          contorno: c.tinta,
          linea: linea * 0.7);
      caja(21.5, 0, 6.5, c.oro);
      // Fuste entre dos anillos rojos, basa y plinto trenzado
      const pie = _suelo - _apoyo;
      caja(8.5, 33, pie - 32, c.azul);
      caja(11.5, 30, 35.5, c.rojo, 2.6);
      caja(11.5, pie - 34, pie - 28.5, c.rojo, 2.6);
      pieza(
          Path()
            ..moveTo(-9.5, pie - 28.5)
            ..quadraticBezierTo(-10, pie - 23, -14, pie - 21)
            ..lineTo(14, pie - 21)
            ..quadraticBezierTo(10, pie - 23, 9.5, pie - 28.5)
            ..close(),
          c.oro);
      caja(16, pie - 21, pie - 15.5, c.purpuraClaro);
      caja(22, pie - 15.5, pie, c.oro);
      caja(18.5, pie - 12, pie - 3.5, c.purpura);
      pintarTrenza(canvas,
          punto: (s, w) => Offset(-17.5 + 35 * s, pie - 7.75 + w),
          amplitud: 2.3,
          ondas: 2.5,
          grosor: 1.6,
          color: c.claro,
          contorno: c.tinta,
          linea: linea * 0.5);
      canvas.restore();
    }

    pintarCruzMozarabe(canvas, const Offset(0, 1), 55, c, pixeles: 55 * escala, letras: true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorArco anterior) => anterior.c != c;
}
