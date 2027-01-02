// Santo Rosario de Jesús: cuentas, turnos y textos
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:missale_mozarabicum/models/app_settings.dart';
import 'package:missale_mozarabicum/providers/settings_selectors.dart';
import 'package:missale_mozarabicum/rosario/rezo_screen.dart';
import 'package:missale_mozarabicum/rosario/rosario_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:missale_mozarabicum/rosario/textos_rosario_catolico.dart';
import 'package:missale_mozarabicum/rosario/pasos_rosario.dart';
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';

void main() {
  test('cada cuenta se reza una vez y en su orden', () {
    for (final s in [...series, ...seriesCatolico]) {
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
        if (p.clase == ClasePaso.repetida) expect(esCuentaGrande(p.cuenta!), false);
        if (p.clase == ClasePaso.padreNuestro) expect(esCuentaGrande(p.cuenta!), true);
        if (p.cuenta != null) expect(p.rezadas, p.cuenta);
      }
      expect(pasos.where((p) => p.clase == ClasePaso.repetida).length, 53);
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
    for (final c in [credo, credoCatolico]) {
      final texto = c.map((l) => l.texto).join(' ').toLowerCase();
      expect(texto, contains('creo en el espíritu santo'));
      expect(texto, isNot(contains('procede')));
      expect(texto, isNot(contains('y del hijo')));
    }
  });

  test('misterios de cada día de la semana', () {
    // Del lunes 14 al domingo 20 de diciembre de 2026
    expect([for (var d = 14; d <= 20; d++) serieDelDia(DateTime(2026, 12, d), edicionIcae).codigo],
        ['gozosos', 'dolorosos', 'gloriosos', 'gozosos', 'dolorosos', 'gloriosos', 'gloriosos']);
    expect([
      for (var d = 14; d <= 20; d++) serieDelDia(DateTime(2026, 12, d), edicionOriginal).codigo
    ], ['c_gozosos', 'c_dolorosos', 'c_gloriosos', 'c_luminosos', 'c_dolorosos', 'c_gozosos', 'c_gloriosos']);
  });

  test('cada edición reza su rosario', () {
    String todo(SerieMisterios s) => [
          for (final p in pasosDe(s)) ...[p.titulo, for (final l in p.lineas) l.texto]
        ].join(' ');
    for (final s in series) {
      expect(todo(s), contains('Señor Jesucristo, Hijo de Dios,'));
      expect(todo(s), isNot(contains('Dios te salve')));
      expect(todo(s), isNot(contains('Oh Jesús mío')));
    }
    for (final s in seriesCatolico) {
      expect(s.misterios.length, 5);
      expect(todo(s), contains('Dios te salve, María'));
      expect('Oh Jesús mío'.allMatches(todo(s)).length, 6);
      expect(todo(s), contains('Salve'));
      expect(todo(s), isNot(contains('Ten piedad de mí')));
      expect(todo(s), isNot(contains('Oración de Jesús')));
    }
    // Santa María y las otras 53 invocaciones
    expect(letaniasVirgen.expand((l) => l).where((l) => l.$2 == 'Ruega por nosotros.').length, 54);
  });

  for (final (edicion, titulo) in [(edicionIcae, 'Santo Rosario de Jesús'), (edicionOriginal, 'Santo Rosario')]) {
    testWidgets('el rosario de la edición $edicion se reza entero', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [edicionProvider.overrideWithValue(edicion)],
        child: const MaterialApp(home: RosarioScreen()),
      ));
      await tester.pumpAndSettle();
      expect(find.text(titulo), findsOneWidget);
      expect(find.text('Misterios Luminosos'), edicion == edicionOriginal ? findsOneWidget : findsNothing);
      final serie = serieDelDia(DateTime.now(), edicion);
      await tester.tap(find.text(serie.nombre));
      await tester.pumpAndSettle();
      for (var i = 0; i < pasosDe(serie).length; i++) {
        expect(find.byType(RezoScreen), findsOneWidget);
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
      }
      expect(find.byType(RezoScreen), findsNothing);
    });
  }

  test('en las letanías no hay ninguna repetida', () {
    final virgen = [for (final l in letaniasVirgen.expand((l) => l)) if (l.$2 == 'Ruega por nosotros.') l.$1];
    expect(virgen.toSet().length, virgen.length);
  });
}
