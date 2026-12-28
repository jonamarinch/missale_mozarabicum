import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:missale_mozarabicum/models/app_settings.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';
import 'package:missale_mozarabicum/services/descarga.dart';
import 'package:missale_mozarabicum/services/misa_pdf.dart';
import 'package:missale_mozarabicum/services/misa_word.dart';
import 'package:missale_mozarabicum/services/textos_misa.dart';

enum _Salida { pdf, word, imprimir }

/// Se elige una Misa cargada y cómo se quiere, y se descarga (en PDF o en Word) o se imprime
class ExportarPdfScreen extends StatefulWidget {
  const ExportarPdfScreen({super.key});

  @override
  State<ExportarPdfScreen> createState() => _ExportarPdfScreenState();
}

const _idiomas = {
  'la,es': 'Latín y español, en dos columnas',
  'es': 'Español',
  'la': 'Latín',
  'en': 'Inglés',
  'la,en': 'Latín e inglés, en dos columnas',
};

class _ExportarPdfScreenState extends State<ExportarPdfScreen> {
  late Future<List<Fiesta>> _fiestas = _cargar();
  String _codigo = proximaCelebracion(DateTime.now()).codigo;
  ContenidoPdf _contenido = ContenidoPdf.misa;
  String _idioma = 'la,es';
  String _edicion = edicionIcae;
  bool _letraGrande = false;
  bool _ocupado = false;

  Future<List<Fiesta>> _cargar() async =>
      (await Future.wait(fiestasCargadas.map(getFiesta))).whereType<Fiesta>().toList();

  Future<void> _crear(Fiesta fiesta, _Salida salida) async {
    final avisos = ScaffoldMessenger.of(context);
    setState(() => _ocupado = true);
    // Que se vea «Preparando…» antes de empezar: crear el documento ocupa al navegador unos segundos
    await Future<void>.delayed(const Duration(milliseconds: 60));
    try {
      final textos = await cargarTextosMisa(fiesta);
      if (textos.isEmpty) throw 'no hay conexión';
      final opciones = OpcionesMisaPdf(
        contenido: _contenido,
        idiomas: _idioma.split(','),
        edicion: _edicion,
        letraGrande: _letraGrande,
      );
      // Todas las lenguas elegidas tienen que tener texto
      final salen = textosDelPdf(textos, opciones).where((t) => !esTituloFiesta(t));
      for (final i in opciones.idiomas) {
        if (!salen.any((t) => t.textoPara(i, _edicion).trim().isNotEmpty)) throw 'no hay texto en ese idioma y edición';
      }
      final nombre = [
        fiesta.nombre_es.replaceAll(RegExp(r'[\\/:*?"<>|]'), ''),
        if (_contenido.archivo.isNotEmpty) _contenido.archivo,
        _idioma.replaceAll(',', '-'),
        if (_edicion == edicionOriginal) 'original',
        if (_letraGrande) 'letra grande',
      ].join(' - ');
      switch (salida) {
        case _Salida.word:
          descargarArchivo(await misaWord(textos: textos, opciones: opciones), '$nombre.docx', tipoWord);
        case _Salida.pdf:
          await Printing.sharePdf(bytes: await misaPdf(textos: textos, opciones: opciones), filename: '$nombre.pdf');
        case _Salida.imprimir:
          final pdf = await misaPdf(textos: textos, opciones: opciones);
          await Printing.layoutPdf(onLayout: (_) async => pdf, name: nombre);
      }
    } catch (e) {
      avisos.showSnackBar(SnackBar(content: Text('No se ha podido crear el documento: $e')));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  /// Próxima fecha en que se celebra, para reconocerla en la lista
  String _fecha(String codigo) {
    final hoy = DateTime.now();
    final fechas = celebracionesCercaDe(hoy.year)
        .entries
        .where((e) => e.value == codigo && diasHasta(hoy, e.key) >= 0)
        .map((e) => e.key)
        .toList()
      ..sort();
    return fechas.isEmpty ? '' : ' · ${DateFormat("d 'de' MMMM 'de' y", 'es').format(fechas.first)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Misas en PDF o Word')),
      body: FutureBuilder<List<Fiesta>>(
        future: _fiestas,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          final fiestas = snap.data ?? const <Fiesta>[];
          if (fiestas.isEmpty) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('No se ha podido conectar.'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => setState(() => _fiestas = _cargar()),
                  child: const Text('Volver a intentarlo'),
                ),
              ]),
            );
          }
          final fiesta = fiestas.firstWhere((f) => f.codigo == _codigo, orElse: () => fiestas.first);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _lista('Misa', fiesta.codigo, {for (final f in fiestas) f.codigo: f.nombre_es + _fecha(f.codigo)},
                      (v) => _codigo = v),
                  _lista('Contenido', _contenido.name, {for (final c in ContenidoPdf.values) c.name: c.nombre},
                      (v) => _contenido = ContenidoPdf.values.byName(v)),
                  _lista('Idioma', _idioma, _idiomas, (v) => _idioma = v),
                  _lista(
                      'Edición',
                      _edicion,
                      const {edicionIcae: 'ICAE, la de la parroquia', edicionOriginal: 'Original'},
                      (v) => _edicion = v),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Letra grande'),
                    subtitle: const Text('Para leer desde el altar'),
                    value: _letraGrande,
                    onChanged: _ocupado ? null : (v) => setState(() => _letraGrande = v),
                  ),
                  const SizedBox(height: 20),
                  if (_ocupado)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Preparando el documento…', textAlign: TextAlign.center),
                    )
                  else
                    Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFA32A2A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                        onPressed: () => _crear(fiesta, _Salida.pdf),
                        icon: const Icon(Icons.download),
                        label: const Text('Descargar PDF'),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2B579A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                        onPressed: () => _crear(fiesta, _Salida.word),
                        icon: const Icon(Icons.download),
                        label: const Text('Descargar Word'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                        onPressed: () => _crear(fiesta, _Salida.imprimir),
                        icon: const Icon(Icons.print),
                        label: const Text('Imprimir'),
                      ),
                    ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _lista(String etiqueta, String valor, Map<String, String> opciones, void Function(String) elegir) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: DropdownButtonFormField<String>(
          key: ValueKey(etiqueta),
          initialValue: valor,
          isExpanded: true,
          decoration: InputDecoration(labelText: etiqueta),
          items: [
            for (final o in opciones.entries)
              DropdownMenuItem(value: o.key, child: Text(o.value, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: _ocupado ? null : (v) => setState(() => elegir(v!)),
        ),
      );
}
