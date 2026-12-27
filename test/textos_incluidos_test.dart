// Los textos que van dentro de la web (assets/textos/) son los de todas las fiestas del calendario
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/services/textos_incluidos.dart';
import 'package:missale_mozarabicum/services/textos_misa.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final omitir = File('assets/textos/adv1.json').existsSync() ? null : 'sin los textos del importador';

  test('cada fiesta se abre sin Firestore, entera y en orden', () async {
    for (final codigo in fiestasCargadas) {
      final f = await getFiesta(codigo);
      expect(f!.nombre_es, isNotEmpty);
      final t = await cargarTextosMisa(f);
      expect(t.length, greaterThan(codigo == 'cua_viernes_santo' ? 100 : 470), reason: codigo);
      // Las ferias no llevan preparación (decisión del usuario, 12/12/2026), ni el Viernes Santo, que no es misa
      if (partesDe(f).contains(ParteMisa.preparacion)) {
        expect(textosDeParte(t, ParteMisa.preparacion).length, greaterThan(52), reason: codigo);
      }
      for (var i = 2; i < t.length; i++) {
        expect(t[i].orden, greaterThan(t[i - 1].orden), reason: codigo);
      }
    }
    expect(await fiestaIncluida('no_existe'), null);
  }, skip: omitir);
}
