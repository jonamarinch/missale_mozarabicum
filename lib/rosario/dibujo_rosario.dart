// Las cuentas del rosario, con los hexágonos y los colores de las presentaciones de la parroquia:
// azul para el Padre nuestro, coral para la oración de Jesús (o el avemaría) y centro claro en las ya rezadas.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/widgets/cruz_mozarabe.dart';
import 'package:missale_mozarabicum/rosario/pasos_rosario.dart';

class ColoresRosario {
  final Color pequena, grande, rezada, hilo, halo;
  final ColoresMozarabes cruz;
  const ColoresRosario._(this.pequena, this.grande, this.rezada, this.hilo, this.halo, this.cruz);

  factory ColoresRosario.de(BuildContext context) => Theme.of(context).brightness == Brightness.dark
      ? ColoresRosario._(const Color(0xFFD9755A), const Color(0xFF7F9FD6), const Color(0xFFFFF0CC),
          const Color(0xFF7A675C), const Color(0xFFFFD98A), ColoresMozarabes.de(context))
      : ColoresRosario._(const Color(0xFFE97F62), const Color(0xFF7C9BD2), const Color(0xFFFFF0CC),
          const Color(0xFFD9A48F), const Color(0xFFF2B84B), ColoresMozarabes.de(context));

  Color de(int cuenta) => esCuentaGrande(cuenta) ? grande : pequena;
}

/// Hexágono con los vértices a los lados, como en las presentaciones
Path hexagono(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    final q = c + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

/// Cuenta: maciza si falta por rezar, con el centro claro si ya se ha rezado
void _cuenta(Canvas canvas, Offset c, double r, Color color, Color centro, {double llena = 0}) {
  canvas.drawPath(hexagono(c, r), Paint()..color = color);
  if (llena > 0) canvas.drawPath(hexagono(c, r * 0.66 * llena), Paint()..color = centro);
}

/// Halo de la cuenta que se tiene entre los dedos
void _halo(Canvas canvas, Offset c, double r, Color color) {
  canvas.drawPath(hexagono(c, r * 1.75), Paint()..color = color.withValues(alpha: 0.30));
  canvas.drawPath(
      hexagono(c, r * 1.42),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, r * 0.16)
        ..color = color);
}

/// Medalla que une el aro con las cuentas de entrada; se ilumina en el último Gloria
void _medalla(Canvas canvas, Offset c, double r, ColoresRosario colores, {bool actual = false}) {
  if (actual) {
    r *= 1.25;
    canvas.drawCircle(c, r * 1.75, Paint()..color = colores.halo.withValues(alpha: 0.30));
    canvas.drawCircle(
        c,
        r * 1.42,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, r * 0.16)
          ..color = colores.halo);
  }
  canvas.drawCircle(c, r, Paint()..color = actual ? colores.grande : colores.hilo);
  if (actual) canvas.drawCircle(c, r * 0.62, Paint()..color = colores.rezada);
}

/// La cruz del rosario, con la forma de las hispanas; los brazos quedan al 34 % del alto, donde sale la cuerda
void _cruz(Canvas canvas, Offset arriba, double alto, ColoresMozarabes colores,
    {bool actual = false, required Color halo}) {
  if (actual) {
    canvas.drawCircle(arriba + Offset(0, alto / 2), alto * 0.62, Paint()..color = halo.withValues(alpha: 0.30));
  }
  pintarCruzMozarabe(canvas, arriba + Offset(0, alto * 0.34), alto * 0.34, colores);
}

/// El rosario entero: se ve de un vistazo lo rezado, lo que falta y por dónde se va
class RosarioEntero extends StatelessWidget {
  final int rezadas;
  final int? actual;
  final Widget? centro;

  const RosarioEntero({super.key, required this.rezadas, this.actual, this.centro});

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Rosario: $rezadas de $numeroDeCuentas cuentas rezadas',
        child: CustomPaint(
          painter: _PintorRosario(rezadas: rezadas, actual: actual, colores: ColoresRosario.de(context)),
          child: LayoutBuilder(
            builder: (context, c) => Padding(
              // El centro del aro, por encima de las cuentas de entrada
              padding: EdgeInsets.fromLTRB(c.maxWidth * 0.2, c.maxHeight * 0.12, c.maxWidth * 0.2,
                  c.maxHeight * (_PintorRosario.parteColgante + 0.06)),
              child: Center(child: centro),
            ),
          ),
        ),
      );
}

class _PintorRosario extends CustomPainter {
  /// Parte de la altura que ocupan la cruz y las cinco cuentas de entrada
  static const parteColgante = 0.34;

  final int rezadas;
  final int? actual;
  final ColoresRosario colores;

  _PintorRosario({required this.rezadas, required this.actual, required this.colores});

  @override
  void paint(Canvas canvas, Size size) {
    final altoAro = size.height * (1 - parteColgante);
    final margen = size.height * 0.05;
    final ancho = math.min(size.width - 2 * margen, altoAro * 1.75);
    final aro = Rect.fromCenter(
      center: Offset(size.width / 2, margen + (altoAro - margen) / 2),
      width: ancho,
      height: altoAro - margen,
    );

    // El aro empieza abajo, en la medalla, y se recorre como las agujas del reloj
    final camino = Path()..addArc(aro, math.pi / 2, math.pi * 2 - 0.0001);
    final medida = camino.computeMetrics().first;

    // Separación: una unidad entre pequeñas y algo más alrededor de las grandes y de la medalla
    const holgura = 1.5;
    final sitios = <double>[];
    var u = holgura;
    for (var i = 6; i < numeroDeCuentas; i++) {
      if (i > 6) u += esCuentaGrande(i) || esCuentaGrande(i - 1) ? holgura : 1;
      sitios.add(u);
    }
    final unidad = medida.length / (u + holgura);
    final r = unidad * 0.47;

    final hilo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r * 0.22)
      ..color = colores.hilo;
    canvas.drawPath(camino, hilo);

    final puntos = <int, Offset>{
      for (var i = 6; i < numeroDeCuentas; i++) i: medida.getTangentForOffset(sitios[i - 6] * unidad)!.position,
    };

    // Cuentas de entrada, colgando de la medalla hasta la cruz
    final medalla = aro.bottomCenter;
    final fin = size.height - margen * 0.4;
    final altoCruz = (fin - medalla.dy) * 0.34;
    final arribaCruz = fin - altoCruz;
    final paso = (arribaCruz - medalla.dy) / 7.2;
    for (final (i, k) in [(5, 1.3), (4, 2.7), (3, 3.7), (2, 4.7), (1, 6.1)]) {
      puntos[i] = medalla + Offset(0, paso * k);
    }
    canvas.drawLine(medalla, Offset(medalla.dx, arribaCruz), hilo);
    final rColgante = math.min(r, paso * 0.5);

    _cruz(canvas, Offset(medalla.dx, arribaCruz), altoCruz, colores.cruz, actual: actual == 0, halo: colores.halo);
    _medalla(canvas, medalla, r * 1.15, colores, actual: actual == numeroDeCuentas);

    for (final MapEntry(key: i, value: p) in puntos.entries) {
      if (i == actual) continue;
      final base = i < 6 ? rColgante : r;
      _cuenta(canvas, p, esCuentaGrande(i) ? base * 1.25 : base, colores.de(i), colores.rezada,
          llena: i < rezadas ? 1 : 0);
    }
    // La actual, encima de todas
    final a = actual;
    if (a != null && a > 0 && a < numeroDeCuentas) {
      final p = puntos[a]!;
      _halo(canvas, p, r * 1.35, colores.halo);
      _cuenta(canvas, p, r * 1.5, colores.de(a), colores.rezada, llena: 1);
    }
  }

  @override
  bool shouldRepaint(_PintorRosario o) => o.rezadas != rezadas || o.actual != actual || o.colores.hilo != colores.hilo;
}

/// Las cuentas que se están rezando, en grande: la cruz con las de entrada, o la azul con sus diez y la siguiente azul.
/// Es el dibujo de las presentaciones; cada cuenta se llena al rezarla.
class TiraCuentas extends StatelessWidget {
  final Paso paso;

  const TiraCuentas({super.key, required this.paso});

  @override
  Widget build(BuildContext context) {
    final colores = ColoresRosario.de(context);
    // Lo rezado va avanzando con suavidad: la cuenta nueva se llena poco a poco
    final lleno = (paso.rezadas + (paso.cuenta != null && paso.cuenta! > 0 ? 1 : 0)).toDouble();
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: lleno),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
        builder: (context, v, _) => CustomPaint(
          size: Size.infinite,
          painter: _PintorTira(paso: paso, lleno: v, colores: colores),
        ),
      ),
    );
  }
}

class _PintorTira extends CustomPainter {
  final Paso paso;
  final double lleno;
  final ColoresRosario colores;

  _PintorTira({required this.paso, required this.lleno, required this.colores});

  @override
  void paint(Canvas canvas, Size size) {
    final hilo = Paint()
      ..strokeWidth = 1.6
      ..color = colores.hilo;
    final entrada = paso.misterio == 0;
    // (cuenta, posición): en la entrada quedan huecos alrededor de las grandes
    final sitios = entrada
        ? const [(0, 0.2), (1, 1.6), (2, 3.0), (3, 4.0), (4, 5.0), (5, 6.4)]
        : [
            for (var n = 0; n <= 11; n++)
              (
                cuentaGrandeDe(paso.misterio) + n,
                n == 0
                    ? 0.0
                    : n == 11
                        ? 12.0
                        : n + 0.5
              ),
          ];
    final total = sitios.last.$2;
    final radio = math.min(size.width / (total + 1.6) * 0.46, size.height * 0.30);
    final unidad = math.min((size.width - radio * 3.4) / total, radio * 3);
    final x0 = (size.width - unidad * total) / 2;
    final y = size.height / 2;

    // La cruz va con los brazos a la altura de la cuerda, que sale de la punta del brazo y no pasa por encima
    final altoCruz = math.min(size.height * 0.72, radio * 3);
    final xCruz = x0 + unidad * sitios.first.$2;
    canvas.drawLine(Offset(entrada ? xCruz + altoCruz * 0.36 : x0, y), Offset(x0 + unidad * total, y), hilo);
    for (final (i, pos) in sitios) {
      final c = Offset(x0 + unidad * pos, y);
      if (i == 0) {
        _cruz(canvas, c - Offset(0, altoCruz * 0.34), altoCruz, colores.cruz,
            actual: paso.cuenta == 0, halo: colores.halo);
        continue;
      }
      final actual = i == paso.cuenta;
      if (i == medalla) {
        _medalla(canvas, c, radio * (actual ? 0.8 : 0.9), colores, actual: actual);
        continue;
      }
      final r = radio * (esCuentaGrande(i) ? 1.12 : 0.95);
      if (actual) _halo(canvas, c, r * 0.86, colores.halo);
      _cuenta(canvas, c, actual ? r * 1.02 : r * 0.9, colores.de(i), colores.rezada,
          llena: (lleno - i).clamp(0.0, 1.0));
    }
  }

  @override
  bool shouldRepaint(_PintorTira o) => o.paso != paso || o.lleno != lleno || o.colores.hilo != colores.hilo;
}
