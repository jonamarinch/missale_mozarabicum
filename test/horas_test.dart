import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';
import 'package:missale_mozarabicum/services/dias_breviario.dart';
import 'package:missale_mozarabicum/services/horas.dart';
import 'package:missale_mozarabicum/services/santos_breviario.dart';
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
    // El 24 de diciembre, la vigilia de Navidad (1/1/2027)
    expect(proximoDiaConHoras(DateTime(2026, 12, 24, 20), con), DateTime(2026, 12, 24));
    expect(codigoDelBreviario(DateTime(2026, 12, 25), con), 'nav1');
    // El 29 de diciembre, Santo Tomás de Canterbury; el 30, Santiago; el 5 de enero, la vigilia de la Epifanía
    expect(proximoDiaConHoras(DateTime(2026, 12, 29), con), DateTime(2026, 12, 29));
    expect(proximoDiaConHoras(DateTime(2026, 12, 30), con), DateTime(2026, 12, 30));
    // San Julián y Santa Basilisa, y la octava de la Epifanía
    expect(proximoDiaConHoras(DateTime(2027, 1, 7), con), DateTime(2027, 1, 7));
    expect(proximoDiaConHoras(DateTime(2027, 1, 10), con), DateTime(2027, 1, 10)); // octava
    expect(codigoDelBreviario(DateTime(2027, 1, 10), con), 'nav4_octava');
    expect(codigoDelBreviario(DateTime(2032, 1, 11), con), 'san_julian_presbitero'); // domingo, con santo
    expect(codigoDelBreviario(DateTime(2030, 1, 13), con), 'octava_epifania'); // domingo
    expect(codigoDelBreviario(DateTime(2027, 1, 13), con), 'octava_epifania');
    // San Félix, por el común de un mártir; San Marcelo, San Ildefonso y la Conversión de San Pablo
    expect(proximoDiaConHoras(DateTime(2027, 1, 14), con), DateTime(2027, 1, 14));
    // San Pablo ermitaño, el 9, como en el libro, y no el 15, el día de su misa
    expect(codigoDelBreviario(DateTime(2027, 1, 9), con), 'san_pablo_ermitano');
    expect(codigoDelBreviario(DateTime(2027, 1, 15), con), 'san_mauro');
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

  test('los santos que solo están en el breviario', () {
    final con = indice.keys.toSet();
    for (final (_, _, codigo, _, _, _) in santosSoloHoras) {
      expect(con, contains(codigo));
      expect(fichasSoloHoras, contains(codigo));
    }
    for (final (_, _, codigo) in otroDiaEnElBreviario) {
      expect(con, contains(codigo));
    }
    // Santa Lucía, en domingo de Adviento, pasa al lunes
    expect(codigoDelBreviario(DateTime(2026, 12, 13), con), isNot('san_lucia'));
    expect(codigoDelBreviario(DateTime(2026, 12, 14), con), 'san_lucia');
    expect(codigoDelBreviario(DateTime(2027, 12, 14), con), 'san_justo_abundio');
    expect(colorDelBreviario(DateTime(2026, 12, 14), con), colorMartires);
    expect(codigoDelBreviario(DateTime(2027, 1, 18), con), 'san_prisca');
    expect(codigoDelBreviario(DateTime(2027, 1, 8), con), 'san_cuarenta_martires');
    expect(codigoDelBreviario(DateTime(2027, 1, 20), con), 'san_fabian_sebastian');
    expect(codigoDelBreviario(DateTime(2027, 1, 21), con), 'san_ines');
    expect(codigoDelBreviario(DateTime(2027, 1, 22), con), 'san_vicente');
    expect(codigoDelBreviario(DateTime(2027, 1, 24), con), 'san_babiles');
    expect(codigoDelBreviario(DateTime(2027, 1, 28), con), 'san_tirso');
    expect(codigoDelBreviario(DateTime(2027, 2, 2), con), 'san_purificacion');
    expect(codigoDelBreviario(DateTime(2027, 2, 5), con), 'san_agueda');
    expect(codigoDelBreviario(DateTime(2027, 2, 6), con), 'san_vedasto_amando');
    expect(codigoDelBreviario(DateTime(2027, 2, 7), con), 'dep9'); // domingo antes de la Ceniza
    expect(codigoDelBreviario(DateTime(2027, 2, 8), con), 'san_dorotea'); // trasladada del domingo 7
    expect(codigoDelBreviario(DateTime(2027, 2, 10), con), 'cua_ceniza');
    expect(codigoDelBreviario(DateTime(2027, 2, 12), con), 'san_eulalia_barcelona');
    expect(codigoDelBreviario(DateTime(2027, 1, 31), con), 'san_ciro_juan');
    // El 16, el libro pone a San Alejo (nueve lecciones) y el Triunfo de la Cruz (seis capas): San Alejo queda el 17, con su misa
    expect(codigoDelBreviario(DateTime(2027, 7, 16), con), 'san_triunfo_cruz');
    expect(codigoDelBreviario(DateTime(2027, 7, 17), con), 'san_alejo');
    expect(codigoDeFecha(DateTime(2027, 7, 17)), 'san_alejo');
    // En la semana de Pascua no hay santo: la Pascua de 2027 es el 28 de marzo
    expect(codigoDelBreviario(DateTime(2027, 3, 28), con), isNot('san_marcelo_marzo'));
    expect(codigoDelBreviario(DateTime(2027, 4, 3), con), isNot('san_teodosia'));
    // Y no pasan al calendario de las misas
    expect(codigoDeFecha(DateTime(2027, 1, 11)), isNull);
  });

  test('los días libres del tiempo corriente son de diario o de Santa María', () {
    final con = indice.keys.toSet();
    expect(codigoDelBreviario(DateTime(2028, 2, 21), con), 'feria2'); // un lunes antes de la Ceniza
    // El jueves después de la Ceniza no tiene oficio propio; desde el primer domingo ya no hay diario corriente
    expect(codigoDelBreviario(DateTime(2027, 2, 11), con), 'feria5');
    expect(codigoDelBreviario(DateTime(2027, 2, 25), con), isNot('feria5'));
    expect(codigoDelBreviario(DateTime(2027, 6, 10), con), 'feria5');
    expect(codigoDelBreviario(DateTime(2027, 8, 21), con), 'sabado_santa_maria');
    expect(codigoDelBreviario(DateTime(2027, 11, 3), con), 'feria4');
    // Los domingos, el Corpus (27 de mayo) y los días con santo no son de diario
    expect(codigoDelBreviario(DateTime(2027, 9, 19), con), isNot(startsWith('feria')));
    expect(codigoDelBreviario(DateTime(2027, 5, 27), con), isNot('feria5'));
    expect(codigoDelBreviario(DateTime(2027, 6, 8), con), 'san_medardo_gildardo');
    for (final e in diasDelBreviario(2027, con).entries) {
      if (e.value.startsWith('feria')) {
        expect(e.value, 'feria${e.key.weekday + 1}');
        // Salvo los dos santos del misal que no están en el breviario
        expect(codigoDeFecha(e.key), anyOf(isNull, 'san_clementino_teodoro', 'san_marcelo'));
      }
    }
    expect(nombreHora('visperas2', 'es', codigo: 'feria2'), 'Vísperas');
    expect(nombreHora('visperas2', 'es'), 'Segundas vísperas');
    expect(nombreHora('visperas2', 'es', codigo: 'cua1_mie'), 'Vísperas');
    expect(nombreHora('visperas2', 'es', codigo: 'cua1'), 'Segundas vísperas');
  });

  test('la octava del Corpus y los domingos después de Pentecostés', () {
    final con = indice.keys.toSet();
    // En 2027, el Corpus es el 27 de mayo y su octava termina el 3 de junio
    expect(codigoDelBreviario(DateTime(2027, 5, 23), con), 'dpe1');
    expect(codigoDelBreviario(DateTime(2027, 5, 27), con), 'dpe_cc');
    expect(codigoDelBreviario(DateTime(2027, 5, 28), con), 'octava_corpus');
    expect(codigoDelBreviario(DateTime(2027, 5, 30), con), isNot('octava_corpus')); // domingo
    expect(codigoDelBreviario(DateTime(2027, 6, 3), con), 'octava_corpus');
    expect(codigoDelBreviario(DateTime(2027, 6, 4), con), isNot('octava_corpus'));
    // En 2038 el Corpus cae en San Juan; en 2030, la octava incluye San Juan (24 de junio)
    expect(codigoDelBreviario(DateTime(2030, 6, 24), con), isNot('octava_corpus'));
    expect(colorDelBreviario(DateTime(2027, 5, 28), con), colorDeCodigo('dpe_cc'));
    // No pasa al calendario de las misas
    expect(codigoDeFecha(DateTime(2027, 5, 28)), isNot('octava_corpus'));
    for (final c in ['dpe2', 'dpe3', 'dpe4', 'dpe5', 'dpe6', 'dpe7', 'dpe_ante_ayuno']) {
      expect(con, contains(c));
    }
  });

  test('el ayuno de San Cipriano', () {
    const con = {'ayuno_cip1', 'ayuno_cip2', 'ayuno_cip3'};
    List<String?> dias(int a) => [for (var d = 10; d <= 13; d++) codigoDelBreviario(DateTime(a, 9, d), con)];
    expect(dias(2028), [null, 'ayuno_cip1', 'ayuno_cip2', 'ayuno_cip3']);
    expect(dias(2027), ['ayuno_cip1', 'ayuno_cip2', null, 'ayuno_cip3']); // el 12 es domingo
    expect(codigoDelBreviario(DateTime(2028, 9, 11), indice.keys.toSet()), 'ayuno_cip1');
    expect(colorDeOficio('ayuno_cip1'), colorAdviento);
    expect(fichasSoloHoras['ayuno_cip1']!.nombre_es, 'Primer día del ayuno de San Cipriano');
    expect(nombreHora('visperas2', 'es', codigo: 'ayuno_cip1'), 'Vísperas');
  });

  // Toda fiesta tiene sus horas, menos las que el libro no trae (1/1/2027)
  test('no falta ninguna hora de las que da el libro', () async {
    final indice = jsonDecode(File('assets/horas/indice.json').readAsStringSync()) as Map<String, dynamic>;
    for (final e in indice.entries) {
      if (const {'difuntos', 'pas_vigilia', 'cua_jueves_santo', 'cua_viernes_santo'}.contains(e.key)) continue;
      final horas = List<String>.from(e.value as List);
      // El libro no trae nona los viernes y los sábados de Cuaresma
      final sinNona = RegExp(r'^cua\d_(vie|sab)$').hasMatch(e.key);
      for (final h in ['maitines', 'prima', 'tercia', 'sexta', if (!sinNona) 'nona']) {
        expect(horas, contains(h), reason: e.key);
      }
    }
  });
  test('ningún día se queda sin oficio', () async {
    final con = indice.keys.toSet();
    for (var y = 2027; y <= 2060; y++) {
      final dias = diasDelBreviario(y, con);
      for (var d = DateTime(y, 1, 1); d.year == y; d = DateTime(d.year, d.month, d.day + 1)) {
        expect(dias[d], isNotNull, reason: '$d');
      }
    }
    // Los que repiten el de otro día
    for (final MapEntry(key: codigo, value: (de, _, _, _)) in repeticiones.entries) {
      expect(con, contains(de), reason: codigo);
    }
    expect(codigoDelBreviario(DateTime(2028, 1, 10), con), 'nav4_infraoctava');
    expect(codigoDelBreviario(DateTime(2027, 4, 6), con), 'pascual_mar');
    expect(codigoDelBreviario(DateTime(2027, 5, 17), con), 'pen1_infraoctava');
    expect(codigoDelBreviario(DateTime(2027, 12, 23), con), 'adv6_jue');
    expect(codigoDelBreviario(DateTime(2027, 9, 12), con), 'dpe5_rep');
    expect(colorDeOficio('pen1_infraoctava'), colorDeCodigo('pen1'));
    final ficha = await fichaDelBreviario('adv2_mar');
    expect(ficha?.codigo, 'adv2_lun');
    expect(ficha?.nombre_es, 'Martes de la segunda semana de Adviento');
    // San Matías, en los bisiestos, el 25
    expect(codigoDelBreviario(DateTime(2031, 2, 24), con), 'san_matias');
    expect(codigoDelBreviario(DateTime(2028, 2, 25), con), 'san_matias');
  });

  test('los fieles difuntos', () {
    const con = {'difuntos', 'feria3', 'feria4'};
    expect(codigoDelBreviario(DateTime(2027, 11, 2), con), 'difuntos');
    // En 2031 el 2 de noviembre es domingo
    expect(codigoDelBreviario(DateTime(2031, 11, 2), con), isNot('difuntos'));
    expect(codigoDelBreviario(DateTime(2031, 11, 3), con), 'difuntos');
  });

  test('el ayuno de San Martín', () {
    const con = {'ayuno_nov1', 'ayuno_nov2', 'ayuno_nov3'};
    List<String?> dias(int a) => [for (var d = 7; d <= 11; d++) codigoDelBreviario(DateTime(a, 11, d), con)];
    expect(dias(2027), [null, 'ayuno_nov1', 'ayuno_nov2', 'ayuno_nov3', null]);
    expect(dias(2026).take(4), ['ayuno_nov1', null, 'ayuno_nov2', 'ayuno_nov3']); // el 8 es domingo
    expect(codigoDelBreviario(DateTime(2027, 11, 8), indice.keys.toSet()), 'ayuno_nov1');
    expect(colorDeOficio('ayuno_nov2'), colorAdviento);
    expect(fichasSoloHoras['ayuno_nov2']!.nombre_es, 'Segundo día del ayuno de San Martín');
    // El calendario de las misas no cambia
    expect(codigoDeFecha(DateTime(2027, 11, 8)), isNot('ayuno_nov1'));
  });

  test('las ferias de Adviento', () {
    final con = indice.keys.toSet();
    // En 2027, el primer domingo de Adviento es el 14 de noviembre y el sexto, el 19 de diciembre
    expect(codigoDelBreviario(DateTime(2027, 11, 14), con), 'adv1');
    expect(codigoDelBreviario(DateTime(2027, 11, 26), con), 'adv2_vie');
    expect(codigoDelBreviario(DateTime(2027, 12, 3), con), 'adv3_vie');
    expect(codigoDelBreviario(DateTime(2027, 12, 17), con), 'adv5_vie');
    expect(codigoDelBreviario(DateTime(2027, 12, 24), con), 'nav_vigilia');
    // Ceden ante el santo del día
    expect(codigoDelBreviario(DateTime(2027, 11, 24), con), 'san_crisogono');
    expect(codigoDelBreviario(DateTime(2027, 11, 15), {'adv1_lun'}), isNull); // San Eugenio tiene misa
    expect(codigoDelBreviario(DateTime(2028, 12, 24), con), 'adv6'); // domingo
    expect(codigoDeFecha(DateTime(2027, 12, 3)), isNull);
    for (final MapEntry(key: n, value: dias) in feriasDeAdviento.entries) {
      for (final d in dias) {
        expect(con, contains('adv${n}_$d'));
        expect(fichasSoloHoras, contains('adv${n}_$d'));
      }
    }
    expect(fichasSoloHoras['adv4_mar']!.nombre_es, 'Martes de la cuarta semana de Adviento');
    expect(colorDeOficio('adv1_lun'), colorAdviento);
    expect(colorDeOficio('nav_vigilia'), colorAdviento);
    expect(nombreHora('visperas2', 'es', codigo: 'adv1_lun'), 'Vísperas');
  });

  test('días de diario de Cuaresma', () {
    final con = indice.keys.toSet();
    expect(codigoDelBreviario(DateTime(2027, 2, 17), con), 'cua1_mie');
    expect(colorDelBreviario(DateTime(2027, 2, 17), con), colorAdviento);
    // Los que no tienen misa se encienden al tener horas, y ceden ante el santo
    final todas = {...con, for (var n = 1; n <= 5; n++) for (final d in ['lun', 'mar', 'jue', 'sab']) 'cua${n}_$d'};
    expect(codigoDelBreviario(DateTime(2027, 2, 18), todas), 'cua1_jue');
    expect(codigoDelBreviario(DateTime(2027, 2, 15), todas), 'san_valentin');
    expect(codigoDelBreviario(DateTime(2028, 3, 6), todas), 'cua1_lun');
    expect(fichasSoloHoras['cua1_jue']!.nombre_es, 'Jueves de la primera semana de Cuaresma');
    expect(codigoDeFecha(DateTime(2027, 2, 18)), isNull);
  });

  test('las ferias de Cuaresma', () {
    final con = indice.keys.toSet();
    // En 2027, el primer domingo de Cuaresma es el 14 de febrero
    expect(codigoDelBreviario(DateTime(2027, 2, 14), con), 'cua1');
    expect(codigoDelBreviario(DateTime(2029, 2, 19), con), 'cua1_lun');
    // San Valentín, que cae en ese domingo, pasa al lunes
    expect(codigoDelBreviario(DateTime(2027, 2, 15), con), 'san_valentin');
    expect(codigoDelBreviario(DateTime(2027, 2, 17), con), 'cua1_mie');
    expect(codigoDelBreviario(DateTime(2027, 2, 18), con), 'cua1_jue');
    expect(fichasSoloHoras['cua1_mar']?.nombre_es, 'Martes de la primera semana de Cuaresma');
    expect(colorDeOficio('cua1_lun'), colorDeCodigo('cua1'));
    expect(nombreHora('visperas2', 'es', codigo: 'cua1_lun'), 'Vísperas');
    // Las ferias no entran en el calendario de las misas
    expect(codigoDeFecha(DateTime(2029, 2, 19)), isNull);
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
