// Misas en PDF: la Misa entera, los propios o las lecturas, en un idioma o en dos columnas
// emparejadas, como en el Word de la parroquia (petición del usuario, 12/12/2026).
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:missale_mozarabicum/models/texto.dart';
import 'package:missale_mozarabicum/services/textos_misa.dart';
import 'package:missale_mozarabicum/widgets/build_texto_widgets.dart' show partirLineasMarcadas;

enum ContenidoPdf {
  misa('Misa completa', ''),
  preparacion('Preparación antes de la misa', 'preparación'),
  propios('Solo los propios', 'propios'),
  lecturas('Solo las lecturas', 'lecturas');

  final String nombre, archivo;
  const ContenidoPdf(this.nombre, this.archivo);
}

class OpcionesMisaPdf {
  final ContenidoPdf contenido;

  /// Un idioma, o dos para verlos en columnas
  final List<String> idiomas;
  final String edicion;
  final bool letraGrande;

  const OpcionesMisaPdf({
    required this.contenido,
    required this.idiomas,
    required this.edicion,
    this.letraGrande = false,
  });
}

const rojoImpreso = PdfColor.fromInt(0xFFB00020);
const _violeta = PdfColor.fromInt(0xFF6A2C91);

final marcaDeFormato = RegExp(r'<([rkbni]+)>(.*?)</>', dotAll: true);
final _simbolos = RegExp('[✠♦]');
final vinetaImpresa = RegExp(r'^((?:<[rkbni]+>)?)([●○■]) ');
const vinetasImpresas = ['●', '○', '■'];

/// Aspecto de un tipo de texto en el PDF y en el Word: el mismo que en la app (services/estilos_factory.dart)
class EstiloImpreso {
  final PdfColor color;
  final double escala;
  final bool negrita, cursiva, centrado, mayusculas;
  const EstiloImpreso({
    this.color = PdfColors.black,
    this.escala = 1,
    this.negrita = false,
    this.cursiva = false,
    this.centrado = false,
    this.mayusculas = false,
  });
}

EstiloImpreso estiloImpreso(int tipo) => switch (tipo) {
      2 => const EstiloImpreso(color: rojoImpreso, cursiva: true),
      4 => const EstiloImpreso(color: rojoImpreso, negrita: true, centrado: true),
      5 => const EstiloImpreso(color: rojoImpreso, negrita: true, centrado: true, mayusculas: true, escala: 1.08),
      6 || 7 => const EstiloImpreso(negrita: true),
      8 => const EstiloImpreso(negrita: true, centrado: true, escala: 1.35),
      9 => const EstiloImpreso(color: _violeta, negrita: true, centrado: true, mayusculas: true, escala: 1.08),
      _ => const EstiloImpreso(),
    };

/// Los textos que salen en el PDF con esas opciones
List<Texto> textosDelPdf(List<Texto> textos, OpcionesMisaPdf opciones) {
  final elegidos = switch (opciones.contenido) {
    ContenidoPdf.misa => [
        for (final t in textos)
          if (!t.preparacion) t
      ],
    ContenidoPdf.preparacion => textosDeParte(textos, ParteMisa.preparacion),
    ContenidoPdf.propios => soloPropios(textos),
    ContenidoPdf.lecturas => soloLecturas(textos),
  };
  return [
    for (final t in elegidos)
      if (t.perteneceA(opciones.edicion) &&
          opciones.idiomas.any((i) => t.textoPara(i, opciones.edicion).trim().isNotEmpty))
        t,
  ];
}

Future<Uint8List> misaPdf({required List<Texto> textos, required OpcionesMisaPdf opciones}) async {
  Future<pw.Font> fuente(String n) async => pw.Font.ttf(await rootBundle.load('assets/fonts/$n.ttf'));
  final m = _Maquetador(
    opciones: opciones,
    normal: await fuente('Cardo-Regular'),
    negrita: await fuente('Cardo-Bold'),
    cursiva: await fuente('Cardo-Italic'),
    simbolos: await fuente('SimbolosMisal'),
  );
  final visibles = textosDelPdf(textos, opciones);

  final laminas = <String, pw.MemoryImage>{};
  for (final t in visibles) {
    for (final n in Texto.laminasDe(t.textoPara(opciones.idiomas.first, opciones.edicion))) {
      laminas[n] ??= pw.MemoryImage((await rootBundle.load('assets/laminas/$n')).buffer.asUint8List());
    }
  }
  return m.crear(visibles, laminas);
}

class _Maquetador {
  final OpcionesMisaPdf opciones;
  final pw.Font normal, negrita, cursiva, simbolos;

  _Maquetador({
    required this.opciones,
    required this.normal,
    required this.negrita,
    required this.cursiva,
    required this.simbolos,
  });

  static const _margen = 48.0;
  static const _canal = 18.0; // entre columnas
  static const _formato = PdfPageFormat.a4;

  bool get _dosColumnas => opciones.idiomas.length > 1;
  double get _cuerpo => _dosColumnas ? (opciones.letraGrande ? 14 : 10.5) : (opciones.letraGrande ? 18 : 12);
  double get _interlinea => _cuerpo * 0.12;
  double get _ancho => _formato.width - 2 * _margen;
  double get _anchoColumna => _dosColumnas ? (_ancho - _canal) / 2 : _ancho;
  double get _altoUtil => _formato.height - 2 * _margen - 24;

  Future<Uint8List> crear(List<Texto> textos, Map<String, pw.MemoryImage> laminas) {
    final edicion = opciones.edicion;
    final titulo = textos.isEmpty ? '' : Texto.sinMarcas(textos.first.textoPara(opciones.idiomas.last, edicion));

    final hijos = <pw.Widget>[];
    var trasCabecera = false;
    for (var i = 0; i < textos.length; i++) {
      final t = textos[i];
      final anterior = i > 0 ? textos[i - 1] : null;

      // Una línea en blanco donde el Word la tiene, o al cambiar de sección
      final hueco = opciones.idiomas.any((l) => t.huecoPara(l) > 0) ||
          (t.seccion != null && anterior?.seccion != null && t.seccion != anterior!.seccion);

      // Un título no se queda solo al final de la página: se pide sitio para él y lo que sigue
      final cabecera = const {4, 5, 8, 9}.contains(t.tipo);
      if (cabecera && !trasCabecera && i > 0) hijos.add(pw.NewPage(freeSpace: _cuerpo * 11));
      trasCabecera = cabecera;
      hijos.add(pw.SizedBox(height: hueco ? _cuerpo : _cuerpo * 0.35));

      final nombres = Texto.laminasDe(t.textoPara(opciones.idiomas.first, edicion));
      if (nombres.isNotEmpty) {
        hijos.add(pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 6),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
            for (final n in nombres)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 6),
                child: pw.ConstrainedBox(
                  constraints: pw.BoxConstraints(maxHeight: 170, maxWidth: _ancho / nombres.length - 12),
                  child: pw.Image(laminas[n]!, fit: pw.BoxFit.contain),
                ),
              ),
          ]),
        ));
        continue;
      }

      final columnas = [
        for (final l in opciones.idiomas) (tipo: t.tipoPara(l), lineas: _lineas(t.textoPara(l, edicion))),
      ];
      if (!_dosColumnas) {
        for (final l in columnas.single.lineas) {
          hijos.add(_linea(l, columnas.single.tipo));
        }
      } else {
        for (final (a, b) in _emparejar(columnas[0].lineas, columnas[1].lineas)) {
          hijos.add(pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.SizedBox(width: _anchoColumna, child: _bloque(a, columnas[0].tipo)),
            pw.SizedBox(width: _canal),
            pw.SizedBox(width: _anchoColumna, child: _bloque(b, columnas[1].tipo)),
          ]));
        }
      }
    }

    const gris = PdfColors.grey600;
    final doc = pw.Document(title: titulo, author: 'Missale Mozarabicum');
    doc.addPage(pw.MultiPage(
      maxPages: 400,
      pageTheme: pw.PageTheme(
        pageFormat: _formato,
        margin: const pw.EdgeInsets.all(_margen),
        theme: pw.ThemeData.withFont(
            base: normal, bold: negrita, italic: cursiva, boldItalic: negrita, fontFallback: [simbolos]),
      ),
      footer: (c) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text(titulo, style: const pw.TextStyle(fontSize: 8.5, color: gris)),
          pw.Text('${c.pageNumber}', style: const pw.TextStyle(fontSize: 9, color: gris)),
        ]),
      ),
      build: (_) => hijos,
    ));
    return doc.save();
  }

  /// Líneas del texto; las marcas que pasan de una a otra quedan cerradas en cada una
  List<String> _lineas(String texto) => texto.trim().isEmpty ? [] : partirLineasMarcadas(texto);

  pw.Widget _bloque(List<String> lineas, int tipo) =>
      pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [for (final l in lineas) _linea(l, tipo)]);

  // --- Columnas emparejadas -------------------------------------------------

  /// Parte los dos textos en filas que van una junto a la otra. Si tienen los mismos párrafos, uno con
  /// uno; si no, por la parte que ocupan en el total. Cada fila cabe holgada en una página.
  List<(List<String>, List<String>)> _emparejar(List<String> a, List<String> b) {
    final pa = _parrafos(a), pb = _parrafos(b);
    if (a.isEmpty || b.isEmpty || pa.length != pb.length) return _trocear(a, b);
    return [
      for (var i = 0; i < pa.length; i++) ...[
        if (i > 0) ([''], ['']),
        ..._trocear(pa[i], pb[i]),
      ],
    ];
  }

  List<List<String>> _parrafos(List<String> lineas) {
    final res = <List<String>>[[]];
    for (final l in lineas) {
      if (Texto.sinMarcas(l).trim().isEmpty) {
        if (res.last.isNotEmpty) res.add([]);
      } else {
        res.last.add(l);
      }
    }
    if (res.last.isEmpty && res.length > 1) res.removeLast();
    return res;
  }

  List<(List<String>, List<String>)> _trocear(List<String> a, List<String> b) {
    if (math.max(_alto(a), _alto(b)) <= _altoUtil * 0.3) return [(a, b)];
    final (a1, a2) = _mitades(a);
    final (b1, b2) = _mitades(b);
    if (a2.isEmpty && b2.isEmpty) return [(a, b)];
    return [..._trocear(a1, b1), ..._trocear(a2, b2)];
  }

  /// Corta por el cambio de línea más cercano a la mitad o, si es una sola, por un fin de frase
  (List<String>, List<String>) _mitades(List<String> lineas) {
    if (lineas.length > 1) {
      final total = _alto(lineas);
      var suma = 0.0, mejor = 1, distancia = double.infinity;
      for (var i = 1; i < lineas.length; i++) {
        suma += _alto([lineas[i - 1]]);
        // Mejor en una línea en blanco
        final d = (suma - total / 2).abs() * (lineas[i].trim().isEmpty ? 0.5 : 1);
        if (d < distancia) (mejor, distancia) = (i, d);
      }
      return (lineas.sublist(0, mejor), lineas.sublist(mejor));
    }
    if (lineas.isEmpty || lineas.single.length < 160) return (lineas, const []);
    final l = lineas.single;
    final dentroDeMarca = [for (final m in marcaDeFormato.allMatches(l)) (m.start, m.end)];
    int? corte;
    for (final m in RegExp(r'[.:;?!»] ').allMatches(l)) {
      if (dentroDeMarca.any((r) => m.end > r.$1 && m.end < r.$2)) continue;
      if (corte == null || (m.end - l.length / 2).abs() < (corte - l.length / 2).abs()) corte = m.end;
    }
    if (corte == null || corte >= l.length) return (lineas, const []);
    return ([l.substring(0, corte).trimRight()], [l.substring(corte)]);
  }

  /// Alto aproximado, para decidir dónde partir
  double _alto(List<String> lineas) {
    final porLinea = _anchoColumna / (_cuerpo * 0.44);
    return lineas.fold(0.0, (s, l) => s + (Texto.sinMarcas(l).length / porLinea).ceil().clamp(1, 999) * _cuerpo * 1.45);
  }

  // --- Una línea con sus marcas ---------------------------------------------

  pw.Widget _linea(String linea, int tipo) {
    if (Texto.sinMarcas(linea).trim().isEmpty) return pw.SizedBox(height: _cuerpo * 0.9);
    final e = estiloImpreso(tipo);
    final m = vinetaImpresa.firstMatch(linea);
    if (m != null) {
      final apertura = m.group(1)!;
      final paso = _cuerpo * 1.4;
      return pw.Padding(
        padding: pw.EdgeInsets.only(left: paso * vinetasImpresas.indexOf(m.group(2)!)),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.SizedBox(width: paso, child: _rico(apertura.isEmpty ? m.group(2)! : '$apertura${m.group(2)!}</>', e)),
          pw.Expanded(child: _rico(apertura + linea.substring(m.end), e)),
        ]),
      );
    }
    // El coro va con sangría, como en la app; en columnas no, que son estrechas
    return pw.Padding(
      padding: pw.EdgeInsets.only(left: tipo == 7 && !_dosColumnas ? 14 : 0),
      child: pw.SizedBox(width: double.infinity, child: _rico(linea, e)),
    );
  }

  pw.Widget _rico(String texto, EstiloImpreso e) {
    final trozos = <pw.InlineSpan>[];
    void anadir(String s, String marcas) {
      if (e.mayusculas) s = s.toUpperCase();
      var color = e.color;
      var negrita = e.negrita, cursiva = e.cursiva;
      if (marcas.contains('r')) color = rojoImpreso;
      if (marcas.contains('k')) color = PdfColors.black;
      if (marcas.contains('b')) negrita = true;
      if (marcas.contains('n')) negrita = false;
      if (marcas.contains('i')) cursiva = true;
      final cuerpo = _cuerpo * e.escala;
      final estilo = pw.TextStyle(
        fontSize: cuerpo,
        color: color,
        lineSpacing: _interlinea,
        fontWeight: negrita ? pw.FontWeight.bold : pw.FontWeight.normal,
        fontStyle: cursiva ? pw.FontStyle.italic : pw.FontStyle.normal,
      );
      // Las cruces y los rombos, siempre en rojo
      s.splitMapJoin(_simbolos, onMatch: (m) {
        trozos.add(pw.TextSpan(
          text: m.group(0),
          style: estilo.copyWith(color: rojoImpreso, fontSize: m.group(0) == '♦' ? cuerpo * 0.5 : cuerpo),
        ));
        return '';
      }, onNonMatch: (n) {
        if (n.isNotEmpty) trozos.add(pw.TextSpan(text: n, style: estilo));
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

    return pw.RichText(
      textAlign: e.centrado ? pw.TextAlign.center : pw.TextAlign.left,
      text: pw.TextSpan(children: trozos),
    );
  }
}
