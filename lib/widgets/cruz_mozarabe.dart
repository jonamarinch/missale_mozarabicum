import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/widgets/lazo_mozarabe.dart';

/// Cruz gemada de la tradición hispana, según el modelo del usuario (2/1/2027): brazos que se abren en curva,
/// el inferior más largo, tres botones en cada punta, campo azul con cordón de oro y gemas rojas.
/// La misma silueta está en tool/cruz_mozarabe.py, que hace la letra ✠ (SimbolosMisal) y los iconos.

/// Fuente en la que ✠ es esta cruz
const fuenteCruz = 'SimbolosMisal';

/// Lo que mide el brazo inferior si los otros tres miden 1
const brazoInferior = 1.5;

/// Colores de los códices: oro, azul, púrpura y rojo
class ColoresMozarabes {
  final Color oro, azul, purpura, purpuraClaro, rojo, claro, tinta, letra;
  const ColoresMozarabes._(
      this.oro, this.azul, this.purpura, this.purpuraClaro, this.rojo, this.claro, this.tinta, this.letra);

  factory ColoresMozarabes.de(BuildContext context) => Theme.of(context).brightness == Brightness.dark
      ? const ColoresMozarabes._(Color(0xFFD9A94E), Color(0xFF34598A), Color(0xFF5A3A55), Color(0xFFA27A9B),
          Color(0xFFC2513F), Color(0xFFF0E2C4), Color(0xFF17110E), Color(0xFFE3C283))
      : const ColoresMozarabes._(Color(0xFFD6A13C), Color(0xFF27466F), Color(0xFF55354F), Color(0xFF96708F),
          Color(0xFFB2412F), Color(0xFFF6EAD0), Color(0xFF2E2019), Color(0xFF2E2019));
}

double _medioAncho(double t, double largo) => 0.125 + 0.145 * math.pow(t / largo, 1.8);

/// Dirección del brazo k (arriba, derecha, abajo, izquierda) y su perpendicular
(Offset, Offset) _ejes(int k) {
  final d = Offset(math.sin(k * math.pi / 2), -math.cos(k * math.pi / 2));
  return (d, Offset(-d.dy, d.dx));
}

double _largo(int k) => k == 2 ? brazoInferior : 1.0;

/// Los cuatro brazos, sin botones; con [borde], metidos hacia dentro (el campo azul)
Path _brazos(Offset centro, double brazo, {double borde = 0}) {
  var cruz = Path();
  for (var k = 0; k < 4; k++) {
    final largo = _largo(k);
    final (d, n) = _ejes(k);
    final lados = [
      for (var i = 0; i <= 16; i++)
        (t: (largo - borde * 1.2) * i / 16, w: _medioAncho((largo - borde * 1.2) * i / 16, largo) - borde),
    ];
    Offset punto(double t, double w) => centro + (d * t + n * w) * brazo;
    final p = Path()
      ..addPolygon([
        // Empieza algo antes del centro, para que los brazos se unan bien
        punto(-0.05, lados.first.w),
        for (final l in lados) punto(l.t, l.w),
        for (final l in lados.reversed) punto(l.t, -l.w),
        punto(-0.05, -lados.first.w),
      ], true);
    cruz = k == 0 ? p : Path.combine(PathOperation.union, cruz, p);
  }
  return cruz;
}

/// Sitio y radio de los botones: dos en las esquinas de cada brazo y uno, menor, en medio
List<(Offset, double)> _botones(Offset centro, double brazo) => [
      for (var k = 0; k < 4; k++)
        for (final (lado, r) in [(-1, 0.07), (0, 0.05), (1, 0.07)])
          (
            centro +
                (_ejes(k).$1 * (_largo(k) + (lado == 0 ? 0.015 : 0)) + _ejes(k).$2 * (lado * _medioAncho(1, 1))) *
                    brazo,
            r * brazo
          ),
    ];

/// Silueta de la cruz; [brazo] es el largo de los tres brazos cortos
Path cruzMozarabe(Offset centro, double brazo) {
  final botones = Path();
  for (final (c, r) in _botones(centro, brazo)) {
    botones.addOval(Rect.fromCircle(center: c, radius: r));
  }
  return Path.combine(PathOperation.union, _brazos(centro, brazo), botones);
}

/// Dibuja la cruz gemada. El detalle depende de [pixeles], lo que mide el brazo en pantalla: en pequeño, solo la
/// silueta de oro con la gema. Con [letras], los colgantes, el alfa y la omega.
void pintarCruzMozarabe(Canvas canvas, Offset centro, double brazo, ColoresMozarabes c,
    {double? pixeles, bool letras = false}) {
  final tam = pixeles ?? brazo;
  final linea = math.max(0.022 * brazo, 0.6 * brazo / tam);
  final trazo = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = linea
    ..strokeJoin = StrokeJoin.round
    ..color = c.tinta;
  void pieza(Path p, Color color) {
    canvas.drawPath(p, trazo);
    canvas.drawPath(p, Paint()..color = color);
  }

  void gema(Offset q, double r) {
    canvas.drawCircle(q, r * brazo + linea / 2, Paint()..color = c.tinta);
    canvas.drawCircle(q, r * brazo, Paint()..color = c.oro);
    canvas.drawCircle(q, r * 0.64 * brazo, Paint()..color = c.rojo);
  }

  if (letras) {
    for (final lado in [-1, 1]) {
      // Dos colgantes en cada brazo, como los de las cruces votivas
      for (final (x, largo) in [(0.34, 0.15), (0.6, 0.21)]) {
        final a = centro + Offset(lado * x, _medioAncho(x, 1)) * brazo;
        final b = a + Offset(0, largo * brazo);
        canvas.drawLine(
            a,
            b,
            Paint()
              ..color = c.letra
              ..strokeWidth = linea * 1.3);
        pieza(
            Path()
              ..addPolygon([
                for (final (dx, dy) in [(-0.025, 0.0), (0.025, 0.0), (0.05, 0.13), (-0.05, 0.13)])
                  b + Offset(dx, dy) * brazo
              ], true),
            c.azul);
        canvas.drawCircle(b, 0.032 * brazo, Paint()..color = c.oro);
      }
      final t = TextPainter(
        text: TextSpan(
            text: lado < 0 ? 'α' : 'ω',
            style: TextStyle(
                fontFamily: 'Cardo', fontSize: brazo * 0.46, height: 1, fontWeight: FontWeight.w700, color: c.letra)),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(canvas, centro + Offset(lado * 0.5 * brazo - t.width / 2, 0.58 * brazo));
    }
  }

  pieza(cruzMozarabe(centro, brazo), c.oro);
  if (tam >= 18) {
    for (final (q, r) in _botones(centro, brazo)) {
      canvas.drawCircle(q, r * 0.55, Paint()..color = c.rojo);
    }
  }
  if (tam >= 12) pieza(_brazos(centro, brazo, borde: 0.06), c.azul);
  if (tam >= 18) {
    for (var k = 0; k < 4; k++) {
      final (d, n) = _ejes(k);
      final fin = _largo(k) - 0.22;
      if (tam >= 30) {
        pintarTrenza(canvas,
            punto: (s, w) => centro + (d * (0.06 + s * (fin - 0.06)) + n * w) * brazo,
            amplitud: 0.036,
            ondas: k == 2 ? 2.5 : 1.5,
            grosor: 0.03 * brazo,
            color: c.oro,
            contorno: c.tinta,
            linea: linea * 0.6);
      }
      gema(centro + d * fin * brazo, 0.075);
    }
  }
  gema(centro, tam >= 18 ? 0.095 : 0.12);
}

/// La cruz sola, para los títulos
class CruzMozarabe extends StatelessWidget {
  final double alto;

  const CruzMozarabe({super.key, this.alto = 56});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size(alto * 0.84, alto),
          painter: _PintorCruz(ColoresMozarabes.de(context)),
        ),
      );
}

class _PintorCruz extends CustomPainter {
  final ColoresMozarabes colores;
  _PintorCruz(this.colores);

  @override
  void paint(Canvas canvas, Size size) {
    final brazo = size.height / (1 + brazoInferior + 0.18);
    pintarCruzMozarabe(canvas, Offset(size.width / 2, brazo * 1.09), brazo, colores);
  }

  @override
  bool shouldRepaint(_PintorCruz o) => o.colores != colores;
}
