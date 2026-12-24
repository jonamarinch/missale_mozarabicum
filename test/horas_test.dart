import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';
import 'package:missale_mozarabicum/services/dias_breviario.dart';
import 'package:missale_mozarabicum/services/horas.dart';
import 'package:missale_mozarabicum/screens/portada_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Las horas del breviario que van dentro de la app: todas las del índice existen, son horas conocidas y
/// tienen latín, castellano e inglés en cada texto
void main() {
  final indice = jsonDecode(File('assets/horas/indice.json').readAsStringSync()) as Map<String, dynamic>;

  test('próximo día con horas', () {
    final con = indice.keys.toSet();
    expect(proximoDiaConHoras(DateTime(2026, 12, 24, 20), con), DateTime(2026, 12, 25));
    // El 29 de diciembre, Santo Tomás de Canterbury; el 30, Santiago; el 5 de enero, la vigilia de la Epifanía
    expect(proximoDiaConHoras(DateTime(2026, 12, 29), con), DateTime(2026, 12, 29));
    expect(proximoDiaConHoras(DateTime(2026, 12, 30), con), DateTime(2026, 12, 30));
    // San Julián y Santa Basilisa, y la octava de la Epifanía
    expect(proximoDiaConHoras(DateTime(2027, 1, 7), con), DateTime(2027, 1, 7));
    expect(proximoDiaConHoras(DateTime(2027, 1, 10), con), DateTime(2027, 1, 13));
    // San Félix, por el común de un mártir; San Marcelo, San Ildefonso y la Conversión de San Pablo
    expect(proximoDiaConHoras(DateTime(2027, 1, 14), con), DateTime(2027, 1, 14));
    // San Pablo ermitaño, el 9, como en el libro, y no el 15, el día de su misa
    expect(codigoDelBreviario(DateTime(2027, 1, 9), con), 'san_pablo_ermitano');
    expect(codigoDelBreviario(DateTime(2027, 1, 15), con), isNull);
    expect(codigoDelBreviario(DateTime(2027, 1, 16), con), 'san_marcelo_papa');
    expect(codigoDelBreviario(DateTime(2027, 1, 23), con), 'san_ildefonso');
    expect(codigoDelBreviario(DateTime(2027, 1, 25), con), 'san_conversion_pablo');
  });

  test('días del breviario sin misa', () {
    const con = {'san_silvestre', 'ayuno_epi1', 'ayuno_epi2', 'nav_ayuno', 'nav2', 'nav3', 'nav4'};
    List<String?> enero(int a) => [for (var d = 1; d <= 6; d++) codigoDelBreviario(DateTime(a, 1, d), con)];
    expect(enero(2027), ['nav2', 'ayuno_epi1', 'nav3', 'ayuno_epi2', 'nav_ayuno', 'nav4']);
    expect(enero(2031), ['nav2', 'ayuno_epi1', 'ayuno_epi2', 'nav_ayuno', 'nav3', 'nav4']);
    expect(codigoDelBreviario(DateTime(2026, 12, 31), con), 'san_silvestre');
    // Sin horas cargadas, el día no se enciende; y nunca pasa al calendario de las misas
    expect(codigoDelBreviario(DateTime(2027, 1, 4), {'nav4'}), isNull);
    expect(codigoDeFecha(DateTime(2026, 12, 31)), isNull);
  });

  test('las fechas del libro mandan en las horas, no en las misas', () {
    final con = indice.keys.toSet();
    expect(codigoDelBreviario(DateTime(2026, 12, 29), con), 'san_tomas_canterbury');
    expect(codigoDelBreviario(DateTime(2026, 12, 30), con), 'nav_santiago');
    expect(codigoDeFecha(DateTime(2026, 12, 29)), 'nav_santiago');
    expect(codigoDeFecha(DateTime(2026, 12, 30)), isNull);
    expect(colorDelBreviario(DateTime(2026, 12, 29), con), colorDeCodigo('san_policarpo'));
  });

  testWidgets('la portada lleva al breviario', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting();
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: PortadaScreen())));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Breviary'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Breviary'));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('el índice tiene horas', () => expect(indice, isNotEmpty));

  for (final e in indice.entries) {
    for (final hora in List<String>.from(e.value as List)) {
      test('${e.key} $hora', () {
        expect(horasDelBreviario, contains(hora));
        final textos = jsonDecode(File('assets/horas/${e.key}_$hora.json').readAsStringSync()) as List;
        expect(textos, isNotEmpty);
        for (final t in textos.cast<Map<String, dynamic>>()) {
          for (final campo in ['txt_la', 'txt_es', 'txt_en', 'original_es', 'original_en']) {
            expect((t[campo] as String).trim(), isNotEmpty, reason: '$campo vacío en ${t['orden']}');
          }
        }
      });
    }
  }
}
