import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/services/horas.dart';

/// Las horas del breviario que van dentro de la app: todas las del índice existen, son horas conocidas y
/// tienen latín, castellano e inglés en cada texto
void main() {
  final indice = jsonDecode(File('assets/horas/indice.json').readAsStringSync()) as Map<String, dynamic>;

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
