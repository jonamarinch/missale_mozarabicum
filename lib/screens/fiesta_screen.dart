import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:missale_mozarabicum/config/textos_portada.dart';
import 'package:missale_mozarabicum/models/app_settings.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/models/texto.dart';
import 'package:missale_mozarabicum/services/horas.dart';
import 'package:missale_mozarabicum/services/textos_misa.dart';
import 'package:missale_mozarabicum/widgets/render_texto_fiesta.dart';
import 'package:missale_mozarabicum/widgets/settings_botton.dart';
import 'package:missale_mozarabicum/providers/settings_selectors.dart';

/// Color de la barra de desplazamiento, acorde con el botón de la portada
const Color _colorBarra = Color(0xFFB8AAA1);

/// Pantalla que muestra los textos de una fiesta: una parte de la Misa o solo las lecturas
class FiestaScreen extends ConsumerStatefulWidget {
  final Fiesta fiesta;
  final bool soloLecturas;

  /// Parte de la Misa que se muestra; null, entera
  final ParteMisa? parte;

  /// Hora del breviario que se muestra en lugar de la misa (`visperas`, `maitines`…)
  final String? hora;

  const FiestaScreen({super.key, required this.fiesta, this.soloLecturas = false, this.parte, this.hora});

  @override
  ConsumerState<FiestaScreen> createState() => _FiestaScreenState();
}

/// Estado de la pantalla que gestiona carga y caché
class _FiestaScreenState extends ConsumerState<FiestaScreen> {
  List<Texto> _textos = [];
  bool _isLoading = true;
  final ScrollController _scroll = ScrollController();
  final Map<int, GlobalKey> _claves = {};

  @override
  void initState() {
    super.initState();
    _loadTextos();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadTextos() async {
    final hora = widget.hora;
    final textos = hora != null ? await textosDeHora(widget.fiesta.codigo, hora) : await cargarTextosMisa(widget.fiesta);
    if (!mounted) return;
    setState(() {
      final parte = widget.parte;
      _textos = hora != null
          ? textos
          : widget.soloLecturas
          ? soloLecturas(textos)
          : parte != null
              ? textosDeParte(textos, parte)
              : textos;
      _isLoading = false;
    });
  }

  @override
  void didUpdateWidget(FiestaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si cambia la fiesta, recarga
    if (oldWidget.fiesta.codigo != widget.fiesta.codigo) {
      _loadTextos();
    }
  }

  /// Lleva la pantalla hasta el texto indicado
  void _irA(int indice) {
    final contexto = _claves[indice]?.currentContext;
    if (contexto == null) return;
    Scrollable.ensureVisible(
      contexto,
      alignment: 0.05,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _buscar(List<Texto> visibles, String idioma) async {
    final indice = await showSearch<int?>(
      context: context,
      delegate: _BuscadorMisa(visibles, idioma),
    );
    if (indice != null) {
      // Se espera a que se cierre el buscador antes de desplazar
      WidgetsBinding.instance.addPostFrameCallback((_) => _irA(indice));
    }
  }

  @override
  Widget build(BuildContext context) {
    final idiomaElegido = ref.watch(localeProvider).languageCode;
    final edicion = ref.watch(edicionProvider);

    // Si no hubiera traducción a este idioma, se muestra el latín
    final sinTraduccion = idiomaElegido != 'la' &&
        _textos.length > 1 &&
        !_textos.any((t) =>
            t.perteneceA(edicion) && t.ediciones.isNotEmpty && t.textoPara(idiomaElegido, edicion).trim().isNotEmpty);
    final idioma = sinTraduccion ? 'la' : idiomaElegido;

    final parte = widget.parte;
    final partes = partesDe(widget.fiesta);
    final hora = widget.hora;
    final siguiente =
        hora != null || parte == null || parte == partes.last ? null : partes[partes.indexOf(parte) + 1];

    // Solo lo que pertenece a la edición y tiene texto en este idioma
    final visibles =
        _textos.where((t) => t.perteneceA(edicion) && t.textoPara(idioma, edicion).trim().isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: parte == null && hora == null
            ? null
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(hora != null ? nombreHora(hora, idiomaElegido, codigo: widget.fiesta.codigo) : nombreParte(parte!, idiomaElegido).titulo,
                    style: const TextStyle(fontFamily: 'Cardo', fontSize: 19, fontWeight: FontWeight.w700)),
              ),
        actions: [
          if (visibles.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Buscar o ir a una parte',
              onPressed: () => _buscar(visibles, idioma),
            ),
          const SettingsAppBarButton(),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : visibles.isEmpty
              ? const Center(child: Text('No hay textos para esta fiesta.'))
              : RawScrollbar(
                  controller: _scroll,
                  thumbVisibility: true,
                  interactive: true,
                  thickness: 10,
                  minThumbLength: 56,
                  radius: const Radius.circular(8),
                  thumbColor: _colorBarra.withValues(alpha: 0.85),
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.hora == null && !fiestasCargadas.contains(widget.fiesta.codigo))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Text(
                              _avisoSinRevisar(idiomaElegido),
                              style: TextStyle(fontSize: 13, color: Theme.of(context).hintColor),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (sinTraduccion)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Text(
                              idiomaElegido == 'en'
                                  ? 'The English translation is in preparation. Meanwhile the Latin text is shown.'
                                  : 'La traducción está en preparación. Mientras tanto se muestra el texto latino.',
                              style: TextStyle(fontSize: 13, color: Theme.of(context).hintColor),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        for (var i = 0; i < visibles.length; i++)
                          KeyedSubtree(
                            key: _claves.putIfAbsent(i, () => GlobalKey()),
                            child: renderTextoFiesta(
                              context: context,
                              ref: ref,
                              texto: visibles[i],
                              index: i,
                              textos: visibles,
                              languageCode: idioma,
                              edicion: edicion,
                              // Al cambiar de fila de la tabla del Word se deja un espacio
                              nuevaSeccion: i > 0 &&
                                  visibles[i].seccion != null &&
                                  visibles[i - 1].seccion != null &&
                                  visibles[i].seccion != visibles[i - 1].seccion,
                            ),
                          ),
                        // Al acabar una parte se pasa a la siguiente sin volver atrás
                        if (siguiente != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 48, 16, 0),
                            child: Center(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFA32A2A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                                  textStyle:
                                      const TextStyle(fontFamily: 'Cardo', fontSize: 18, fontWeight: FontWeight.w700),
                                ),
                                iconAlignment: IconAlignment.end,
                                icon: const Icon(Icons.arrow_forward),
                                label: Text(nombreParte(siguiente, idiomaElegido).titulo),
                                onPressed: () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => FiestaScreen(fiesta: widget.fiesta, parte: siguiente)),
                                ),
                              ),
                            ),
                          ),
                        // Espacio al final para leer cómodamente lo último
                        const SizedBox(height: 200),
                      ],
                    ),
                  ),
                ),
    );
  }
}

/// Aviso para las fiestas que aún no están cargadas: solo se ven los textos comunes
String _avisoSinRevisar(String idioma) {
  switch (idioma) {
    case 'en':
      return 'This Mass has not yet been reviewed: only the common texts are shown, without the proper texts of this Sunday.';
    case 'la':
      return 'Haec Missa nondum recognita est: tantum textus communes ostenduntur.';
    default:
      return 'Misa aún sin revisar: solo se muestran los textos comunes, sin los propios de este domingo.';
  }
}

/// Quita acentos y mayúsculas para buscar sin tener que escribirlos
String _normalizar(String texto) {
  const de = 'áàäâéèëêíìïîóòöôúùüûñçæœǽ';
  const a = 'aaaaeeeeiiiioooouuuuncaoa';
  final buffer = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    final i = de.indexOf(c);
    buffer.write(i >= 0 ? a[i] : c);
  }
  return buffer.toString();
}

/// Buscador de la Misa. Sin escribir nada, muestra el índice de secciones.
class _BuscadorMisa extends SearchDelegate<int?> {
  final List<Texto> textos;
  final String idioma;
  late final List<String> _planos = [
    // Las láminas no tienen texto que buscar
    for (final t in textos)
      Texto.laminasDe(t.textoPara(idioma, edicionDe(t))).isNotEmpty
          ? ''
          : Texto.sinMarcas(t.textoPara(idioma, edicionDe(t))).replaceAll('\n', ' '),
  ];

  _BuscadorMisa(this.textos, this.idioma)
      : super(searchFieldLabel: idioma == 'la' ? 'Quaerere…' : 'Buscar en la Misa…');

  /// Edición con la que se muestra un texto (solo afecta al español de la original)
  String edicionDe(Texto t) => t.ediciones.length == 1 ? t.ediciones.first : edicionIcae;

  @override
  List<Widget>? buildActions(BuildContext context) => [
        if (query.isNotEmpty) IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
      ];

  @override
  Widget? buildLeading(BuildContext context) =>
      IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) => _lista(context);

  @override
  Widget buildSuggestions(BuildContext context) => _lista(context);

  Widget _lista(BuildContext context) {
    final consulta = _normalizar(query.trim());
    final resultados = <int>[];
    if (consulta.isEmpty) {
      // Índice: títulos de sección
      for (var i = 0; i < textos.length; i++) {
        if (textos[i].tipo == 5) resultados.add(i);
      }
    } else {
      for (var i = 0; i < textos.length; i++) {
        if (_normalizar(_planos[i]).contains(consulta)) resultados.add(i);
      }
    }
    if (resultados.isEmpty) {
      return const Center(child: Text('Sin resultados'));
    }
    return ListView.separated(
      itemCount: resultados.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, n) {
        final i = resultados[n];
        return ListTile(
          title: Text(_fragmento(_planos[i], consulta), maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: consulta.isEmpty ? null : Text(_seccionDe(i), maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => close(context, i),
        );
      },
    );
  }

  /// Trozo del texto alrededor de lo buscado
  String _fragmento(String texto, String consulta) {
    if (consulta.isEmpty) return texto;
    final pos = _normalizar(texto).indexOf(consulta);
    final inicio = (pos - 40).clamp(0, texto.length);
    return '${inicio > 0 ? '…' : ''}${texto.substring(inicio)}';
  }

  /// Título de la sección en la que está el texto
  String _seccionDe(int i) {
    for (var j = i; j >= 0; j--) {
      if (textos[j].tipo == 5) return _planos[j];
    }
    return '';
  }
}
