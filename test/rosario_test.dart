// Santo Rosario de Jesús: cuentas, turnos y textos
import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/rosario/pasos_rosario.dart';
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';
import 'package:missale_mozarabicum/rosario/voz.dart';

void main() {
  test('cada cuenta se reza una vez y en su orden', () {
    for (final s in series) {
      final pasos = pasosDe(s);
      final gloria = pasos.where((p) => p.clase == ClasePaso.gloria);
      final cuentas = [
        for (final p in pasos)
          if (p.clase != ClasePaso.gloria && p.cuenta != null && p.cuenta! > 0) p.cuenta!,
      ];
      // El Gloria, en la cuenta grande siguiente; el último, en la medalla
      expect([for (final p in gloria) p.cuenta], [5, 16, 27, 38, 49, medalla]);
      expect(cuentas, [for (var i = 1; i < numeroDeCuentas; i++) i]);
      for (final p in pasos) {
        if (p.clase == ClasePaso.jesus) expect(esCuentaGrande(p.cuenta!), false);
        if (p.clase == ClasePaso.padreNuestro) expect(esCuentaGrande(p.cuenta!), true);
        if (p.cuenta != null) expect(p.rezadas, p.cuenta);
      }
      expect(pasos.where((p) => p.clase == ClasePaso.jesus).length, 53);
      expect(pasos.where((p) => p.clase == ClasePaso.padreNuestro).length, 6);
      expect(pasos.where((p) => p.clase == ClasePaso.gloria).length, 6);
      for (var i = 1; i < pasos.length; i++) {
        expect(pasos[i].rezadas, greaterThanOrEqualTo(pasos[i - 1].rezadas));
      }
    }
  });

  test('en el segundo y el cuarto misterio empieza el pueblo', () {
    for (final p in pasosDe(gozosos).where((p) => p.misterio >= 1 && p.misterio <= 5 && p.lineas.isNotEmpty)) {
      expect(p.lineas.first.voz, p.misterio.isEven ? Voz.p : Voz.c);
    }
  });

  test('el Credo no lleva el filioque', () {
    final texto = credo.map((l) => l.texto).join(' ').toLowerCase();
    expect(texto, contains('creo en el espíritu santo'));
    expect(texto, isNot(contains('procede')));
    expect(texto, isNot(contains('y del hijo')));
  });

  test('misterios de cada día de la semana', () {
    // Del lunes 14 al domingo 20 de diciembre de 2026
    expect([for (var d = 14; d <= 20; d++) serieDelDia(DateTime(2026, 12, d)).codigo],
        ['gozosos', 'dolorosos', 'gloriosos', 'gozosos', 'dolorosos', 'gloriosos', 'gloriosos']);
  });

  test('el audio lee todo, en frases cortas y sin signos', () {
    for (final s in series) {
      for (final p in pasosDe(s)) {
        final trozos = trozosDe(p);
        expect(trozos, isNotEmpty);
        for (final t in trozos) {
          final frases = enFrases(t.texto);
          expect(frases.join(' '), comoSeLee(t.texto));
          for (final f in frases) {
            expect(f.length, lessThan(260), reason: f);
            expect(f, isNot(matches('[✠«»/()]')), reason: f);
          }
        }
      }
    }
  });
}
