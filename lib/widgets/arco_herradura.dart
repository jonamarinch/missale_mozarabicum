import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Arco de herradura, el de las iglesias mozárabes, con dovelas alternas rojas y crema y la cruz
/// en el centro. Es el dibujo de la portada.
class ArcoHerradura extends StatelessWidget {
  final double alto;

  const ArcoHerradura({super.key, this.alto = 150});

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox(
        height: alto,
        width: alto * 1.12,
        child: CustomPaint(painter: _PintorArco(oscuro: oscuro)),
      ),
    );
  }
}

class _PintorArco extends CustomPainter {
  final bool oscuro;

  _PintorArco({required this.oscuro});

  @override
  void paint(Canvas canvas, Size size) {
    final rojo = oscuro ? const Color(0xFFC65454) : const Color(0xFFA32A2A);
    final crema = oscuro ? const Color(0xFF4A3F38) : const Color(0xFFF0DFC4);
    final linea = oscuro ? const Color(0xFF8A7767) : const Color(0xFFB08D57);

    final centro = Offset(size.width / 2, size.height * 0.46);
    final fuera = size.height * 0.45;
    final dentro = fuera * 0.68;

    // La herradura pasa del semicírculo: 28° más por cada lado
    const exceso = 28 * math.pi / 180;
    const inicio = math.pi - exceso;
    const barrido = math.pi + 2 * exceso;
    const dovelas = 17; // impar: empieza, termina y tiene la clave en rojo

    final trazo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = linea;

    for (var i = 0; i < dovelas; i++) {
      final a = inicio + barrido * i / dovelas;
      const paso = barrido / dovelas;
      final dovela = Path()
        ..arcTo(Rect.fromCircle(center: centro, radius: fuera), a, paso, true)
        ..arcTo(Rect.fromCircle(center: centro, radius: dentro), a + paso, -paso, false)
        ..close();
      canvas.drawPath(dovela, Paint()..color = i.isEven ? rojo : crema);
      canvas.drawPath(dovela, trazo);
    }

    // Impostas y columnas donde acaba el arco
    final medio = (fuera + dentro) / 2;
    final yPie = centro.dy + medio * math.sin(exceso) + fuera * 0.10;
    for (final lado in [-1.0, 1.0]) {
      final x = centro.dx + lado * medio * math.cos(exceso);
      final ancho = (fuera - dentro) * 1.05;
      final imposta = Rect.fromCenter(center: Offset(x, yPie), width: ancho * 1.35, height: fuera * 0.09);
      final columna = Rect.fromLTRB(x - ancho * 0.36, imposta.bottom, x + ancho * 0.36, size.height - fuera * 0.08);
      final basa = Rect.fromLTRB(x - ancho * 0.6, size.height - fuera * 0.08, x + ancho * 0.6, size.height);
      for (final (r, color) in [(columna, crema), (imposta, rojo), (basa, rojo)]) {
        canvas.drawRect(r, Paint()..color = color);
        canvas.drawRect(r, trazo);
      }
    }

    _cruz(canvas, centro.translate(0, fuera * 0.05), dentro * 0.60, rojo);
  }

  /// Cruz patada, la misma de los iconos
  void _cruz(Canvas canvas, Offset c, double largo, Color color) {
    final estrecho = largo * 0.11, ancho = largo * 0.44;
    final p = Path();
    var primero = true;
    for (final (dx, dy) in [(0.0, -1.0), (1.0, 0.0), (0.0, 1.0), (-1.0, 0.0)]) {
      final px = -dy, py = dx;
      for (final o in [
        Offset(dx * estrecho - px * estrecho, dy * estrecho - py * estrecho),
        Offset(dx * largo - px * ancho, dy * largo - py * ancho),
        Offset(dx * largo * 0.9, dy * largo * 0.9),
        Offset(dx * largo + px * ancho, dy * largo + py * ancho),
      ]) {
        final q = c + o;
        primero ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
        primero = false;
      }
    }
    canvas.drawPath(p..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PintorArco anterior) => anterior.oscuro != oscuro;
}
