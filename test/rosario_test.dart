// Santo Rosario de Jesús: cuentas, turnos y textos
import 'dart:convert';
import 'dart:io';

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

  test('hay una grabación de cada trozo, sin signos que no se leen', () {
    final indice = jsonDecode(File('assets/rosario/indice.json').readAsStringSync()) as Map;
    final usadas = <String>{};
    for (final s in series) {
      for (final p in pasosDe(s)) {
        for (final t in trozosDe(p)) {
          final clave = claveDeAudio(t.texto, t.voz);
          expect(clave, isNot(matches('[✠«»/()]')));
          expect(indice, contains(clave));
          expect(File('assets/rosario/${indice[clave]}').existsSync(), true);
          usadas.add(clave);
        }
      }
    }
    expect(usadas, indice.keys.toSet());
  });
}
