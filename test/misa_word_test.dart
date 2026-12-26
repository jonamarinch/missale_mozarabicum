// Los Word de las Misas, con los textos que van dentro de las webs (assets/textos/). Sin ellos solo se hace la prueba
// de los textos de ejemplo. Con GUARDAR_WORD=carpeta se guardan los Word.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/models/texto.dart';
import 'package:missale_mozarabicum/services/misa_pdf.dart';
import 'package:missale_mozarabicum/services/misa_word.dart';
import 'package:missale_mozarabicum/services/textos_misa.dart';

/// Las letras del documento, sin espacios
String _letras(List<int> docx) {
  final zip = ZipDecoder().decodeBytes(docx);
  final xml = utf8.decode(zip.findFile('word/document.xml')!.content as List<int>);
  return [
    for (final m in RegExp(r'<w:t[^>]*>([^<]*)</w:t>').allMatches(xml))
      m
          .group(1)!
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .replaceAll('&#39;', "'")
          .replaceAll('&amp;', '&')
  ].join().replaceAll(RegExp(r'\s'), '');
}

String _esperado(String texto) =>
    Texto.laminasDe(texto).isNotEmpty ? '' : Texto.sinMarcas(texto).replaceAll(RegExp(r'\s'), '');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fiesta = Fiesta(codigo: 'x', nombre_es: 'Prueba', nombre_en: 'Test', nombre_la: 'Probatio', tiempo: '');

  test('un idioma: marcas, símbolos y signos especiales', () async {
    final textos = ordenarConTitulo(fiesta, [
      Texto.fromFirestore({'orden': 10, 'tipo': 7, 'txt_es': '<r>℟. </>Amén & <b>«así» ✠</>\n\n● Uno', 'txt_la': 'Amen'}),
    ]);
    for (final grande in [false, true]) {
      final o = OpcionesMisaPdf(contenido: ContenidoPdf.misa, idiomas: ['es'], edicion: 'icae', letraGrande: grande);
      expect(_letras(await misaWord(textos: textos, opciones: o)), 'PRUEBA℟.Amén&«así»✠●Uno');
    }
  });

  final reales = Directory('assets/textos').listSync().whereType<File>().where((f) => f.path.endsWith('.json'));

  test('cada Word trae todo el texto de su Misa', () async {
    final salida = Platform.environment['GUARDAR_WORD'];
    for (final f in const ['adv1', 'nav4', 'cua_viernes_santo', 'san_antonio_abad', 'dep1']) {
      final datos = jsonDecode(File('assets/textos/$f.json').readAsStringSync()) as Map<String, dynamic>;
      final textos = ordenarConTitulo(
        Fiesta.fromFirestore(f, datos['ficha'] as Map<String, dynamic>),
        (datos['textos'] as List).map((t) => Texto.fromFirestore(Map<String, dynamic>.from(t as Map))),
      );
      for (final contenido in ContenidoPdf.values) {
        for (final idiomas in const [
          ['la', 'es'],
          ['es'],
          ['la'],
          ['la', 'en'],
        ]) {
          for (final edicion in ['icae', 'original']) {
            final o = OpcionesMisaPdf(contenido: contenido, idiomas: idiomas, edicion: edicion);
            final docx = await misaWord(textos: textos, opciones: o);
            final letras = _letras(docx);
            var total = 0;
            for (final t in textosDelPdf(textos, o)) {
              for (final i in idiomas) {
                total += _esperado(t.textoPara(i, edicion)).length;
              }
            }
            expect(letras.length, total, reason: '$f ${contenido.name} $idiomas $edicion');
            if (idiomas.length == 1) {
              expect(letras, [for (final t in textosDelPdf(textos, o)) _esperado(t.textoPara(idiomas.single, edicion))].join(),
                  reason: '$f ${contenido.name} $idiomas $edicion');
            }
            if (salida != null) {
              File('$salida/${f}_${contenido.name}_${idiomas.join('-')}_$edicion.docx').writeAsBytesSync(docx);
            }
          }
        }
      }
    }
  }, skip: reales.isEmpty ? 'sin los textos de las misas' : null);
}
