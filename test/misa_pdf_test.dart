// Lecturas y PDF de las Misas con los textos reales, que están en el importador (carpeta de arriba, fuera de
// este repositorio). Sin ellos, estas pruebas se saltan.
// Con GUARDAR_PDF=carpeta se guardan los PDF y, junto a cada uno, las palabras que debe contener.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/models/texto.dart';
import 'package:missale_mozarabicum/services/misa_pdf.dart';
import 'package:missale_mozarabicum/services/textos_misa.dart';

final _datos = Directory('../data/4_comparar');

/// El Viernes Santo no es misa y va aparte (config/triduo), sin partes ni textos en data/4_comparar
final _misas = [for (final f in fiestasCargadas) if (f != 'cua_viernes_santo') f];

/// Misas de Cuaresma con tracto y sin psallendo
final _sinPsallendo = RegExp(r'^cua[1-5]_(mie|vie)$');

List<Texto> _textos(String codigo) {
  final j = jsonDecode(File('${_datos.path}/$codigo.json').readAsStringSync());
  final fiesta = Fiesta(codigo: codigo, nombre_es: 'Fiesta $codigo', nombre_en: codigo, nombre_la: codigo, tiempo: '');
  final prep = jsonDecode(File('../data/4_comparar/preparacion.json').readAsStringSync());
  return ordenarConTitulo(fiesta, [
    for (final t in [...prep['textos'], ...j['textos']])
      Texto.fromFirestore({
        ...t['datos'],
        // En Firestore, txt_la y txt_es llevan las marcas (src/fase5_subir.js)
        'txt_la': t['datos']['marcado_la'] ?? t['datos']['txt_la'],
        'txt_es': t['datos']['marcado_es'] ?? t['datos']['txt_es'],
        'txt_en': t['datos']['marcado_en'] ?? t['datos']['txt_en'],
      }),
  ]);
}

/// Misas de Cuaresma con lectura sapiencial e histórica (Word corregidos del 29/12/2026)
final _dosLecturas = RegExp(r'^cua([1235]_(mie|vie)|4_mie|2|3|4|5)$');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final omitir = _datos.existsSync() ? null : 'sin los datos del importador';

  test('cada fiesta tiene sus cuatro lecturas, en orden y con texto', () {
    for (final f in _misas) {
      final l = soloLecturas(_textos(f));
      // En Cuaresma, la segunda lectura y el tracto van tras la profecía, y las preces tras el salmo
      // La Vigilia Pascual lleva doce profecías con sus tractos y cánticos: solo se mira que tengan texto
      if (f != 'pas_vigilia') expect([
        for (final t in l)
          if (t.tipo == 5 && !const {'LECTIO', 'TRACTUS', 'PRECES'}.contains(Texto.sinMarcas(t.txt_la)))
            Texto.sinMarcas(t.txt_la)
      ], [
        // El ayuno de la Epifanía y la Cuaresma tienen lectura sapiencial e histórica en lugar de profecía
        ...switch (f) {
          'nav_ayuno' => ['LECTIO SAPIENTIALIS', 'LECTURA HISTÓRICA'],
          'cua1' => ['LECTIO PROPHETICA'],
          'cua_ceniza' || 'cua4_vie' => ['LECTIO SAPIENTIALIS'],
          _ when _dosLecturas.hasMatch(f) => ['LECTIO SAPIENTIALIS', 'LECTIO HISTORICA'],
          _ => ['PROFECÍA'],
        },
        if (!_sinPsallendo.hasMatch(f)) 'PSALLENDO',
        'APÓSTOL', 'EVANGELIO',
      ], reason: f);
      for (final edicion in ['icae', 'original']) {
        for (final idioma in ['es', 'la', 'en']) {
          for (final titulo in l.where((t) => t.tipo == 5)) {
            final largo = l
                .where((t) => t.seccion == titulo.seccion && t.perteneceA(edicion))
                .fold(0, (s, t) => s + t.textoPara(idioma, edicion).length);
            expect(largo, greaterThan(100), reason: '$f $edicion $idioma ${titulo.txt_la}');
          }
        }
      }
    }
  }, skip: omitir);

  test('las tres partes forman la misa entera, sin repetir ni perder nada', () {
    for (final f in _misas) {
      final t = _textos(f);
      final partes = [for (final p in ParteMisa.values) textosDeParte(t, p).skip(1).toList()];
      expect([t.first, for (final p in partes) ...p], t, reason: f);
      // La Anunciación y la Epifanía llevan además una rúbrica del usuario
      expect(partes[0].length, const {'san_anunciacion', 'nav4'}.contains(f) ? 53 : 52, reason: f);
      expect(partes[0].first.txt_es, contains('PREPARACIÓN PARA LA MISA'));
      expect(Texto.sinMarcas(partes[1].first.txt_la), startsWith('Ad Missam Officium'));
      expect(partes[2].first.txt_es, 'COMIENZA LA MISA DE LOS FIELES');
      expect(partes[2].length, greaterThan(200));
    }
  }, skip: omitir);

  test('PDF: todas las opciones en unas pocas misas y la completa en las demás', () async {
    final salida = Platform.environment['GUARDAR_PDF'];
    // Con todas las opciones serían 60 PDF por misa, unos 15.000: horas y más de 20 GB de memoria (27/12/2026)
    const conTodo = {'adv1', 'nav1', 'cua1_mie', 'pas_vigilia'};
    for (final f in _misas) {
      final textos = _textos(f);
      if (salida == null && !conTodo.contains(f)) {
        final pdf = await misaPdf(
            textos: textos,
            opciones: OpcionesMisaPdf(
                contenido: ContenidoPdf.values.first, idiomas: const ['la', 'es'], edicion: 'icae', letraGrande: false));
        expect(String.fromCharCodes(pdf.take(5)), '%PDF-', reason: f);
        continue;
      }
      for (final contenido in ContenidoPdf.values) {
        for (final idiomas in const [
          ['la', 'es'],
          ['es'],
          ['la'],
          ['en'],
          ['la', 'en']
        ]) {
          for (final edicion in ['icae', 'original']) {
            for (final grande in [false, true]) {
              final o = OpcionesMisaPdf(contenido: contenido, idiomas: idiomas, edicion: edicion, letraGrande: grande);
              final pdf = await misaPdf(textos: textos, opciones: o);
              expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
              if (salida == null) continue;
              final nombre = [f, contenido.name, idiomas.join('-'), edicion, grande ? 'grande' : 'normal'].join('_');
              File('$salida/$nombre.pdf').writeAsBytesSync(pdf);
              File('$salida/$nombre.txt').writeAsStringSync([
                for (final t in textosDelPdf(textos, o))
                  for (final i in idiomas)
                    if (Texto.laminasDe(t.textoPara(i, edicion)).isEmpty) Texto.sinMarcas(t.textoPara(i, edicion)),
              ].join('\n'));
            }
          }
        }
      }
    }
  }, skip: omitir, timeout: const Timeout(Duration(minutes: 20)));
}
