// Misas en Word (.docx), con las mismas opciones y el mismo aspecto que en PDF (petición del usuario, 26/12/2026).
// Un .docx es un zip con archivos XML: se escriben aquí directamente, sin plantilla.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:missale_mozarabicum/models/texto.dart';
import 'package:missale_mozarabicum/services/misa_pdf.dart';
import 'package:missale_mozarabicum/widgets/build_texto_widgets.dart' show partirLineasMarcadas;
import 'package:pdf/pdf.dart' show PdfColor;

const tipoWord = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';

Future<Uint8List> misaWord({required List<Texto> textos, required OpcionesMisaPdf opciones}) async {
  final visibles = textosDelPdf(textos, opciones);
  final laminas = <String, Uint8List>{};
  for (final t in visibles) {
    for (final n in Texto.laminasDe(t.textoPara(opciones.idiomas.first, opciones.edicion))) {
      laminas[n] ??= (await rootBundle.load('assets/laminas/$n')).buffer.asUint8List();
    }
  }
  return _Word(opciones, laminas).crear(visibles);
}

// Símbolos que no están en las letras corrientes: con la misma fuente que en los Word de la parroquia
final _simbolos = RegExp('[✠♦℣℟●○■]');
const _letraSimbolos = 'Segoe UI Symbol';
const _espacios = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
    'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"';
const _xml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n';
const _relaciones = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';

String _escapar(String s) => const HtmlEscape(HtmlEscapeMode.attribute)
    .convert(s.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), ''));

class _Word {
  final OpcionesMisaPdf opciones;
  final Map<String, Uint8List> laminas;

  _Word(this.opciones, this.laminas);

  // Medidas de Word: twips, 20 por punto. A4 con los márgenes del PDF
  static const _anchoPagina = 11906, _altoPagina = 16838, _margen = 960;
  static const _ancho = _anchoPagina - 2 * _margen;

  bool get _dosColumnas => opciones.idiomas.length > 1;
  double get _cuerpo => _dosColumnas ? (opciones.letraGrande ? 14 : 10.5) : (opciones.letraGrande ? 18 : 12);

  int _dibujos = 0;

  Uint8List crear(List<Texto> textos) {
    final edicion = opciones.edicion;
    final titulo = textos.isEmpty ? '' : Texto.sinMarcas(textos.first.textoPara(opciones.idiomas.last, edicion));
    final cuerpo = StringBuffer();
    for (var i = 0; i < textos.length; i++) {
      final t = textos[i];
      final anterior = i > 0 ? textos[i - 1] : null;
      // Una línea en blanco donde el Word de origen la tiene, o al cambiar de sección
      final hueco = opciones.idiomas.any((l) => t.huecoPara(l) > 0) ||
          (t.seccion != null && anterior?.seccion != null && t.seccion != anterior!.seccion);
      final antes = (_cuerpo * (hueco ? 1 : 0.35) * 20).round();

      final nombres = Texto.laminasDe(t.textoPara(opciones.idiomas.first, edicion));
      if (nombres.isNotEmpty) {
        final dibujo = _parrafo([for (final n in nombres) _lamina(n, nombres.length)].join(), antes: antes, centrado: true);
        cuerpo.write(_dosColumnas ? _fila([dibujo]) : dibujo);
        continue;
      }

      final columnas = [
        for (final l in opciones.idiomas)
          (idioma: l, tipo: t.tipoPara(l), lineas: _lineas(t.textoPara(l, edicion))),
      ];
      if (!_dosColumnas) {
        final c = columnas.single;
        cuerpo.write(_bloque(c.lineas, c.tipo, c.idioma, antes));
        continue;
      }
      final filas = _emparejar(columnas[0].lineas, columnas[1].lineas);
      for (var f = 0; f < filas.length; f++) {
        final espacio = f == 0 ? antes : (_cuerpo * 18).round();
        cuerpo.write(_fila([
          _bloque(filas[f].$1, columnas[0].tipo, columnas[0].idioma, espacio),
          _bloque(filas[f].$2, columnas[1].tipo, columnas[1].idioma, espacio),
        ]));
      }
    }

    // Las dos columnas son una tabla sin bordes, para que cada texto siga junto a su traducción al corregirlo
    final contenido = _dosColumnas && cuerpo.isNotEmpty
        ? '<w:tbl><w:tblPr><w:tblW w:w="$_ancho" w:type="dxa"/><w:tblLayout w:type="fixed"/>'
            '<w:tblCellMar><w:left w:w="0" w:type="dxa"/><w:right w:w="180" w:type="dxa"/></w:tblCellMar></w:tblPr>'
            '<w:tblGrid><w:gridCol w:w="${_ancho ~/ 2}"/><w:gridCol w:w="${_ancho ~/ 2}"/></w:tblGrid>$cuerpo</w:tbl><w:p/>'
        : '$cuerpo';

    final archivos = <String, List<int>>{
      '[Content_Types].xml': utf8.encode('$_xml<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
          '<Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/>'
          '<Override PartName="/word/document.xml" ContentType="$tipoWord.main+xml"/>'
          '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
          '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
          '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>'
          '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>'
          '</Types>'),
      '_rels/.rels': utf8.encode('$_xml<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="$_relaciones/officeDocument" Target="word/document.xml"/>'
          '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>'
          '</Relationships>'),
      'docProps/core.xml': utf8.encode(
          '$_xml<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" '
          'xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>${_escapar(titulo)}</dc:title>'
          '<dc:creator>Missale Mozarabicum</dc:creator></cp:coreProperties>'),
      'word/document.xml': utf8.encode('$_xml<w:document $_espacios '
          'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" '
          'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
          'xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><w:body>$contenido'
          '<w:sectPr><w:footerReference w:type="default" r:id="rId3"/><w:pgSz w:w="$_anchoPagina" w:h="$_altoPagina"/>'
          '<w:pgMar w:top="$_margen" w:right="$_margen" w:bottom="$_margen" w:left="$_margen" w:header="480" w:footer="480" w:gutter="0"/>'
          '</w:sectPr></w:body></w:document>'),
      'word/_rels/document.xml.rels': utf8.encode('$_xml<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="$_relaciones/styles" Target="styles.xml"/>'
          '<Relationship Id="rId2" Type="$_relaciones/settings" Target="settings.xml"/>'
          '<Relationship Id="rId3" Type="$_relaciones/footer" Target="footer1.xml"/>'
          '${[
        for (final (i, n) in laminas.keys.indexed)
          '<Relationship Id="lamina$i" Type="$_relaciones/image" Target="media/$n"/>'
      ].join()}</Relationships>'),
      'word/styles.xml': utf8.encode('$_xml<w:styles $_espacios><w:docDefaults><w:rPrDefault><w:rPr>'
          '<w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:eastAsia="Times New Roman" w:cs="Times New Roman"/>'
          '<w:sz w:val="${_medios(_cuerpo)}"/><w:szCs w:val="${_medios(_cuerpo)}"/><w:lang w:val="es-ES"/>'
          '</w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:before="0" w:after="0" w:line="264" w:lineRule="auto"/>'
          '</w:pPr></w:pPrDefault></w:docDefaults>'
          '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style></w:styles>'),
      // Sin esto, Word lo abre en «Modo de compatibilidad»
      'word/settings.xml': utf8.encode('$_xml<w:settings $_espacios><w:compat><w:compatSetting w:name="compatibilityMode" '
          'w:uri="http://schemas.microsoft.com/office/word" w:val="15"/></w:compat></w:settings>'),
      'word/footer1.xml': utf8.encode('$_xml<w:ftr $_espacios><w:p><w:pPr><w:tabs><w:tab w:val="right" w:pos="$_ancho"/></w:tabs></w:pPr>'
          '<w:r>$_gris<w:t xml:space="preserve">${_escapar(titulo)}</w:t></w:r><w:r>$_gris<w:tab/></w:r>'
          '<w:r>$_gris<w:fldChar w:fldCharType="begin"/></w:r><w:r>$_gris<w:instrText xml:space="preserve"> PAGE </w:instrText></w:r>'
          '<w:r>$_gris<w:fldChar w:fldCharType="separate"/></w:r><w:r>$_gris<w:t>1</w:t></w:r>'
          '<w:r>$_gris<w:fldChar w:fldCharType="end"/></w:r></w:p></w:ftr>'),
      for (final e in laminas.entries) 'word/media/${e.key}': e.value,
    };
    final zip = Archive();
    for (final e in archivos.entries) {
      zip.addFile(ArchiveFile(e.key, e.value.length, e.value));
    }
    return Uint8List.fromList(ZipEncoder().encode(zip));
  }

  static const _gris = '<w:rPr><w:color w:val="757575"/><w:sz w:val="17"/><w:szCs w:val="17"/></w:rPr>';

  /// Tamaño de letra en medios puntos, como lo pide Word
  int _medios(double puntos) => (puntos * 2).round();

  List<String> _lineas(String texto) => texto.trim().isEmpty ? [] : partirLineasMarcadas(texto);

  /// Con los mismos párrafos en los dos idiomas, una fila para cada uno; si no, una sola para todo el texto
  List<(List<String>, List<String>)> _emparejar(List<String> a, List<String> b) {
    final pa = _parrafos(a), pb = _parrafos(b);
    if (a.isEmpty || b.isEmpty || pa.length != pb.length) return [(a, b)];
    return [for (var i = 0; i < pa.length; i++) (pa[i], pb[i])];
  }

  List<List<String>> _parrafos(List<String> lineas) {
    final res = <List<String>>[[]];
    for (final l in lineas) {
      if (Texto.sinMarcas(l).trim().isNotEmpty) {
        res.last.add(l);
      } else if (res.last.isNotEmpty) {
        res.add([]);
      }
    }
    if (res.last.isEmpty && res.length > 1) res.removeLast();
    return res;
  }

  /// Una fila de la tabla; con una sola celda, ocupa las dos columnas
  String _fila(List<String> celdas) => '<w:tr>${_corta(celdas) ? '<w:trPr><w:cantSplit/></w:trPr>' : ''}${[
        for (final c in celdas)
          '<w:tc><w:tcPr><w:tcW w:w="${_ancho ~/ celdas.length}" w:type="dxa"/>'
              '${celdas.length == 1 ? '<w:gridSpan w:val="2"/>' : ''}</w:tcPr>${c.isEmpty ? '<w:p/>' : c}</w:tc>'
      ].join()}</w:tr>';

  /// Las filas cortas no se parten entre dos páginas
  bool _corta(List<String> celdas) => celdas.every((c) => '<w:p>'.allMatches(c).length <= 8 && c.length < 6000);

  String _bloque(List<String> lineas, int tipo, String idioma, int antes) => [
        for (final (i, l) in lineas.indexed) _linea(l, tipo, idioma, i == 0 ? antes : 0),
      ].join();

  String _linea(String linea, int tipo, String idioma, int antes) {
    final e = estiloImpreso(tipo);
    // Un título no se queda solo al final de la página
    final cabecera = const {4, 5, 8, 9}.contains(tipo);
    if (Texto.sinMarcas(linea).trim().isEmpty) return _parrafo('', antes: antes, conSiguiente: cabecera);
    final m = vinetaImpresa.firstMatch(linea);
    if (m != null) {
      final apertura = m.group(1)!, simbolo = m.group(2)!;
      final paso = (_cuerpo * 28).round();
      return _parrafo(
        '${_trozos(apertura.isEmpty ? simbolo : '$apertura$simbolo</>', e, idioma)}<w:r><w:tab/></w:r>'
        '${_trozos(apertura + linea.substring(m.end), e, idioma)}',
        antes: antes,
        sangria: paso * (vinetasImpresas.indexOf(simbolo) + 1),
        colgante: paso,
      );
    }
    return _parrafo(
      _trozos(linea, e, idioma),
      antes: antes,
      centrado: e.centrado,
      conSiguiente: cabecera,
      // El coro va con sangría, como en la app; en columnas no, que son estrechas
      sangria: tipo == 7 && !_dosColumnas ? 280 : 0,
      // Los títulos salen en el panel de navegación de Word
      nivel: switch (tipo) { 8 => 0, 5 => 1, _ => null },
    );
  }

  String _parrafo(String trozos,
          {int antes = 0, bool centrado = false, bool conSiguiente = false, int sangria = 0, int colgante = 0, int? nivel}) =>
      '<w:p><w:pPr>${conSiguiente ? '<w:keepNext/>' : ''}'
      '${antes > 0 ? '<w:spacing w:before="$antes"/>' : ''}'
      '${sangria > 0 ? '<w:ind w:left="$sangria"${colgante > 0 ? ' w:hanging="$colgante"' : ''}/>' : ''}'
      '${centrado ? '<w:jc w:val="center"/>' : ''}'
      '${nivel != null ? '<w:outlineLvl w:val="$nivel"/>' : ''}</w:pPr>$trozos</w:p>';

  /// El texto de una línea, con sus marcas de formato
  String _trozos(String texto, EstiloImpreso e, String idioma) {
    final salida = StringBuffer();
    void anadir(String s, String marcas) {
      var color = e.color;
      if (marcas.contains('r')) color = rojoImpreso;
      if (marcas.contains('k')) color = const PdfColor(0, 0, 0);
      final negrita = !marcas.contains('n') && (e.negrita || marcas.contains('b'));
      final cursiva = e.cursiva || marcas.contains('i');
      final cuerpo = _cuerpo * e.escala;
      void trozo(String t, {bool simbolo = false}) {
        if (t.isEmpty) return;
        final deCruz = t == '✠' || t == '♦'; // siempre en rojo
        salida.write('<w:r><w:rPr>'
            '${simbolo ? '<w:rFonts w:ascii="$_letraSimbolos" w:hAnsi="$_letraSimbolos" w:eastAsia="$_letraSimbolos" w:cs="$_letraSimbolos"/>' : ''}'
            '${negrita ? '<w:b/><w:bCs/>' : ''}${cursiva ? '<w:i/><w:iCs/>' : ''}${e.mayusculas ? '<w:caps/>' : ''}'
            // El corrector no conoce el latín litúrgico: que no lo subraye todo
            '${idioma == 'la' ? '<w:noProof/>' : ''}'
            '<w:color w:val="${_hex(deCruz ? rojoImpreso : color)}"/>'
            '<w:sz w:val="${_medios(t == '♦' ? cuerpo * 0.5 : cuerpo)}"/><w:szCs w:val="${_medios(t == '♦' ? cuerpo * 0.5 : cuerpo)}"/>'
            '<w:lang w:val="${switch (idioma) { 'la' => 'la-Latn', 'en' => 'en-GB', _ => 'es-ES' }}"/></w:rPr>'
            '<w:t xml:space="preserve">${_escapar(t)}</w:t></w:r>');
      }

      s.splitMapJoin(_simbolos, onMatch: (m) {
        trozo(m.group(0)!, simbolo: true);
        return '';
      }, onNonMatch: (n) {
        trozo(n);
        return '';
      });
    }

    var posicion = 0;
    for (final m in marcaDeFormato.allMatches(texto)) {
      if (m.start > posicion) anadir(texto.substring(posicion, m.start), '');
      anadir(m.group(2)!, m.group(1)!);
      posicion = m.end;
    }
    if (posicion < texto.length) anadir(texto.substring(posicion), '');
    return '$salida';
  }

  String _hex(PdfColor c) => [
        for (final v in [c.red, c.green, c.blue]) (v * 255).round().toRadixString(16).padLeft(2, '0')
      ].join().toUpperCase();

  /// Una lámina del Word, con el tamaño que tiene en el PDF
  String _lamina(String nombre, int cuantas) {
    final png = ByteData.sublistView(laminas[nombre]!);
    final ancho = png.getUint32(16), alto = png.getUint32(20); // cabecera del PNG
    final escala = math.min(170 / alto, (_ancho / 20 / cuantas - 12) / ancho);
    final cx = (ancho * escala * 12700).round(), cy = (alto * escala * 12700).round();
    final id = ++_dibujos;
    return '<w:r><w:t xml:space="preserve"> </w:t></w:r><w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0">'
        '<wp:extent cx="$cx" cy="$cy"/><wp:docPr id="$id" name="Lámina $id"/><a:graphic>'
        '<a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic>'
        '<pic:nvPicPr><pic:cNvPr id="$id" name="$nombre"/><pic:cNvPicPr/></pic:nvPicPr>'
        '<pic:blipFill><a:blip r:embed="lamina${laminas.keys.toList().indexOf(nombre)}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
        '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>'
        '</pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r>';
  }
}
