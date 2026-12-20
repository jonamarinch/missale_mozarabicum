// El rezo: una cuenta cada vez, siempre con el rosario entero a la vista para no perderse
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:missale_mozarabicum/providers/liturgical_text_scale_provider.dart';
import 'package:missale_mozarabicum/rosario/dibujo_rosario.dart';
import 'package:missale_mozarabicum/rosario/pasos_rosario.dart';
import 'package:missale_mozarabicum/rosario/rosario_screen.dart';
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';
import 'package:missale_mozarabicum/rosario/voz.dart';
import 'package:missale_mozarabicum/widgets/settings_botton.dart';

class RezoScreen extends ConsumerStatefulWidget {
  final SerieMisterios serie;
  final int inicio;

  const RezoScreen({super.key, required this.serie, this.inicio = 0});

  @override
  ConsumerState<RezoScreen> createState() => _RezoScreenState();
}

class _RezoScreenState extends ConsumerState<RezoScreen> {
  late final List<Paso> _pasos = pasosDe(widget.serie);
  late int _i = widget.inicio;

  Paso get _paso => _pasos[_i];
  bool get _ultimo => _i == _pasos.length - 1;

  // Audio: lee el paso y avanza solo. Cada vez que se cambia de paso o se para, empieza un turno nuevo.
  final Locutor _locutor = crearLocutor();
  bool _sonando = false;
  int _turno = 0;

  /// Trozo que se está leyendo, para resaltarlo
  int? _trozo;

  @override
  void initState() {
    super.initState();
    // Que la pantalla no se apague mientras se reza (si el navegador lo permite)
    unawaited(WakelockPlus.enable().catchError((_) {}));
  }

  @override
  void dispose() {
    _turno++;
    _locutor.callar();
    unawaited(WakelockPlus.disable().catchError((_) {}));
    super.dispose();
  }

  void _ir(int i, {bool porVoz = false}) {
    if (i < 0 || i >= _pasos.length || i == _i) return;
    // Un toque leve en cada cuenta y más fuerte al cambiar de oración
    _pasos[i].clase == ClasePaso.jesus && _paso.clase == ClasePaso.jesus
        ? HapticFeedback.selectionClick()
        : HapticFeedback.mediumImpact();
    setState(() {
      _i = i;
      _trozo = null;
    });
    unawaited(RosarioGuardado.guardar(widget.serie, i));
    if (_sonando && !porVoz) unawaited(_leer());
  }

  Future<void> _escuchar() async {
    if (_sonando) return _parar();
    setState(() => _sonando = true);
    final turno = ++_turno;
    final listo = await _locutor.preparar();
    if (!mounted || turno != _turno) return;
    if (!listo) return _sinAudio();
    await _leer();
  }

  void _sinAudio() {
    _parar();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('No se ha podido cargar el audio. Comprueba la conexión.')));
  }

  void _parar() {
    _turno++;
    _locutor.callar();
    setState(() {
      _sonando = false;
      _trozo = null;
    });
  }

  /// Lee desde el paso actual hasta el final, pasando las cuentas
  Future<void> _leer() async {
    final turno = ++_turno;
    _locutor.callar();
    bool sigue() => mounted && turno == _turno;
    // Una pausa corta: también deja al navegador callar lo anterior
    await Future<void>.delayed(const Duration(milliseconds: 250));
    while (sigue()) {
      final trozos = trozosDe(_paso);
      for (final (k, t) in trozos.indexed) {
        if (!sigue()) return;
        setState(() => _trozo = k);
        final dicho = _locutor.decir(t.texto, t.voz);
        final sig = k + 1 < trozos.length
            ? trozos[k + 1]
            : _ultimo
                ? null
                : trozosDe(_pasos[_i + 1]).first;
        if (sig != null) _locutor.adelantar(sig.texto, sig.voz);
        final bien = await dicho;
        if (!sigue()) return;
        if (!bien) return _sinAudio();
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      if (!sigue()) return;
      if (_ultimo) return _parar();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!sigue()) return;
      _ir(_i + 1, porVoz: true);
    }
  }

  void _siguiente() {
    if (!_ultimo) return _ir(_i + 1);
    unawaited(RosarioGuardado.borrar());
    Navigator.pop(context);
  }

  void _anterior() => _ir(_i - 1);

  Future<void> _elegirParte() async {
    // Primer paso de cada parte
    final partes = <int>[
      for (var i = 0; i < _pasos.length; i++)
        if (i == 0 || _pasos[i].parte != _pasos[i - 1].parte || _pasos[i].misterio == 6) i,
    ];
    final ahora = partes.lastWhere((p) => p <= _i);
    final elegido = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (final i in partes)
            ListTile(
              selected: i == ahora,
              leading: Icon(i == ahora
                  ? Icons.radio_button_checked
                  : i < _i
                      ? Icons.check
                      : Icons.circle_outlined),
              title: Text(
                  switch (_pasos[i]) {
                    Paso(misterio: 0) => 'Invocación',
                    Paso(clase: ClasePaso.letania, :final titulo, :final numero, :final de) =>
                      '$titulo ($numero de $de)',
                    Paso(misterio: 6, :final titulo) => titulo,
                    Paso(:final parte, :final titulo) => '$parte: $titulo',
                  },
                  style: const TextStyle(fontFamily: 'Cardo', fontSize: 17)),
              onTap: () => Navigator.pop(context, i),
            ),
        ],
      ),
    );
    if (elegido != null) _ir(elegido);
  }

  @override
  Widget build(BuildContext context) {
    final paso = _paso;
    final color = Color.lerp(colorDeSerie(widget.serie), Colors.black, 0.08)!;
    // Las cuentas se ven al rezarlas; en las lecturas y las oraciones largas se deja sitio al texto
    final conCuentas =
        const {ClasePaso.cruz, ClasePaso.padreNuestro, ClasePaso.jesus, ClasePaso.gloria}.contains(paso.clase);
    // En el Credo, que es largo, solo la cruz con las cuentas de entrada, como en las presentaciones
    final conTira = conCuentas || paso.clase == ClasePaso.credo;

    return CallbackShortcuts(
      // También los mandos de presentaciones, que envían Av Pág y Re Pág
      bindings: {
        for (final t in [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.pageDown, LogicalKeyboardKey.space])
          SingleActivator(t): _siguiente,
        for (final t in [LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.pageUp]) SingleActivator(t): _anterior,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: color,
            foregroundColor: Colors.white,
            centerTitle: true,
            title: Text(widget.serie.nombre,
                style: const TextStyle(
                    fontFamily: 'Cardo', fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
            actions: [
              IconButton(icon: const Icon(Icons.list), tooltip: 'Ir a otra parte', onPressed: _elegirParte),
              const SettingsAppBarButton(),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(5),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: (_i + 1) / _pasos.length),
                duration: const Duration(milliseconds: 300),
                builder: (_, v, __) => LinearProgressIndicator(
                    value: v, minHeight: 5, color: const Color(0xFFFFD98A), backgroundColor: Colors.white24),
              ),
            ),
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v < -250) _siguiente();
              if (v > 250) _anterior();
            },
            child: LayoutBuilder(
              builder: (context, c) {
                final ancha = c.maxWidth > 820 && c.maxWidth > c.maxHeight;
                final texto = _Texto(
                  key: ValueKey(paso.clase == ClasePaso.jesus ? 'jesus ${paso.misterio}' : _i),
                  paso: paso,
                  trozo: _trozo,
                  grande: ancha ? (c.maxHeight / 430).clamp(1.0, 1.9) : 1,
                );
                final animado = AnimatedSwitcher(duration: const Duration(milliseconds: 220), child: texto);

                // Ordenador o proyector: el rosario a un lado, siempre a la vista, y el texto al otro
                if (ancha) {
                  return Row(
                    children: [
                      SizedBox(
                        width: c.maxWidth * 0.40,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(
                            child: SizedBox(
                              height: math.min(c.maxHeight * 0.8, c.maxWidth * 0.36),
                              child: _Rosario(paso: paso),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            if (conTira)
                              SizedBox(
                                height: 96,
                                child: Padding(
                                    padding: const EdgeInsets.fromLTRB(0, 16, 24, 0), child: TiraCuentas(paso: paso)),
                              ),
                            Expanded(child: animado),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      alignment: Alignment.topCenter,
                      child: conTira
                          ? Column(children: [
                              if (conCuentas)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: SizedBox(
                                    height: (c.maxHeight * 0.34).clamp(130, 250),
                                    child: _Rosario(paso: paso),
                                  ),
                                ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(12, conCuentas ? 0 : 10, 12, conCuentas ? 0 : 12),
                                child: SizedBox(height: 62, child: TiraCuentas(paso: paso)),
                              ),
                            ])
                          : const SizedBox(width: double.infinity),
                    ),
                    Expanded(child: animado),
                  ],
                );
              },
            ),
          ),
          bottomNavigationBar: _Botones(
            color: color,
            texto: _textoBoton(),
            onAnterior: _i == 0 ? null : _anterior,
            onSiguiente: _siguiente,
            sonando: _sonando,
            onEscuchar: _escuchar,
          ),
        ),
      ),
    );
  }

  /// El botón dice lo que viene, para que nadie se pierda
  String _textoBoton() {
    if (_ultimo) return 'Terminar';
    final sig = _pasos[_i + 1];
    return switch (sig.clase) {
      ClasePaso.jesus when sig.numero! > 1 => 'Siguiente cuenta',
      ClasePaso.lectura => '${sig.parte}: ${sig.titulo}',
      ClasePaso.letania => '${sig.titulo} (${sig.numero} de ${sig.de})',
      _ => sig.titulo,
    };
  }
}

/// El rosario entero con el número de la cuenta en el centro
class _Rosario extends StatelessWidget {
  final Paso paso;
  const _Rosario({required this.paso});

  @override
  Widget build(BuildContext context) {
    final tinta = Theme.of(context).colorScheme.onSurface;
    return RosarioEntero(
      rezadas: paso.rezadas,
      actual: paso.cuenta,
      centro: Semantics(
        liveRegion: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (paso.parte != paso.titulo)
                Text(paso.parte,
                    style: TextStyle(fontFamily: 'Cardo', fontSize: 16, color: tinta.withValues(alpha: 0.75))),
              if (paso.clase == ClasePaso.jesus)
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: '${paso.numero}',
                        style: const TextStyle(fontSize: 46, height: 1.1, fontWeight: FontWeight.w700)),
                    TextSpan(
                        text: ' de ${paso.de}', style: TextStyle(fontSize: 18, color: tinta.withValues(alpha: 0.7))),
                  ]),
                  style: TextStyle(fontFamily: 'Cardo', color: tinta),
                )
              else
                Text(paso.titulo,
                    style: TextStyle(
                        fontFamily: 'Cardo', fontSize: 22, height: 1.3, fontWeight: FontWeight.w700, color: tinta)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Botones extends StatelessWidget {
  final Color color;
  final String texto;
  final VoidCallback? onAnterior;
  final VoidCallback onSiguiente;
  final bool sonando;
  final VoidCallback onEscuchar;

  const _Botones({
    required this.color,
    required this.texto,
    required this.onAnterior,
    required this.onSiguiente,
    required this.sonando,
    required this.onEscuchar,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Row(
                children: [
                  IconButton.outlined(
                    onPressed: onAnterior,
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Anterior',
                    style: IconButton.styleFrom(minimumSize: const Size(60, 60)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(60),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        textStyle: const TextStyle(fontFamily: 'Cardo', fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      onPressed: onSiguiente,
                      child: Text(texto, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    onPressed: onEscuchar,
                    icon: Icon(sonando ? Icons.pause : Icons.volume_up),
                    tooltip: sonando ? 'Parar' : 'Escuchar',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(60, 60),
                      backgroundColor: sonando ? const Color(0xFFFFD98A) : color,
                      foregroundColor: sonando ? Colors.black87 : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Lo que se reza en este paso
class _Texto extends ConsumerStatefulWidget {
  final Paso paso;
  final double grande;

  /// Trozo que se está leyendo en voz alta (ver `trozosDe`)
  final int? trozo;

  const _Texto({super.key, required this.paso, required this.grande, this.trozo});

  @override
  ConsumerState<_Texto> createState() => _TextoState();
}

class _TextoState extends ConsumerState<_Texto> {
  final Map<int, GlobalKey> _claves = {};

  @override
  void initState() {
    super.initState();
    _seguir();
  }

  @override
  void didUpdateWidget(_Texto anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.trozo != widget.trozo) _seguir();
  }

  /// Desplaza el texto para que siempre se vea lo que se lee
  void _seguir() {
    final trozo = widget.trozo;
    if (trozo == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final contexto = mounted ? _claves[trozo]?.currentContext : null;
      if (contexto == null) return;
      Scrollable.ensureVisible(contexto, alignment: 0.25, duration: const Duration(milliseconds: 350));
    });
  }

  /// Un trozo del texto, resaltado mientras se lee
  Widget _marcar(int k, Widget hijo) => AnimatedContainer(
        key: _claves.putIfAbsent(k, GlobalKey.new),
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFF2B84B).withValues(alpha: k == widget.trozo ? 0.24 : 0),
          borderRadius: BorderRadius.circular(10),
        ),
        child: hijo,
      );

  @override
  Widget build(BuildContext context) {
    final paso = widget.paso;
    final grande = widget.grande;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final rojo = oscuro ? const Color(0xFFFF6B6B) : const Color(0xFFB00020);
    final tinta = oscuro ? Colors.white : Colors.black87;
    final escala = ref.watch(liturgicalTextScaleProvider) * grande;
    final base = TextStyle(fontFamily: 'Cardo', fontSize: 18.5 * escala, height: 1.45, color: tinta);

    /// Las cruces, en rojo
    List<InlineSpan> conCruces(String s) => [
          for (final (i, t) in s.split('✠').indexed) ...[
            if (i > 0) TextSpan(text: '✠', style: TextStyle(color: rojo, fontWeight: FontWeight.w400)),
            TextSpan(text: t),
          ],
        ];

    /// «C:» en rojo y letra normal; «P:» en negrita, como en las presentaciones
    Widget linea(int k, Voz voz, String texto, {double aumento = 1, bool primera = true}) => Padding(
          padding: EdgeInsets.only(bottom: 8 * escala),
          child: _marcar(
              k,
              Text.rich(
                TextSpan(children: [
                  if (primera)
                    TextSpan(
                        text: voz == Voz.c ? 'C: ' : 'P: ',
                        style: TextStyle(color: voz == Voz.c ? rojo : null, fontWeight: FontWeight.w700)),
                  ...conCruces(texto),
                ]),
                style: base.copyWith(
                    fontSize: base.fontSize! * aumento, fontWeight: voz == Voz.p ? FontWeight.w700 : FontWeight.w400),
              )),
        );

    Widget titulo(String s) => Padding(
          padding: EdgeInsets.only(bottom: 12 * escala),
          child: Text(s.toUpperCase(),
              textAlign: TextAlign.center,
              style: base.copyWith(
                  fontSize: 19 * escala, height: 1.25, letterSpacing: 0.8, fontWeight: FontWeight.w700, color: rojo)),
        );

    Widget rubrica(String s, {TextAlign align = TextAlign.center}) => Padding(
          padding: EdgeInsets.only(bottom: 12 * escala),
          child: Text(s, textAlign: align, style: base.copyWith(fontStyle: FontStyle.italic, color: rojo)),
        );

    final lectura = paso.lectura;
    final letania = paso.letania;
    final contenido = <Widget>[
      if (lectura != null) ...[
        _marcar(
          0,
          Column(children: [
            Text(paso.parte,
                textAlign: TextAlign.center, style: base.copyWith(fontSize: 17 * escala, fontStyle: FontStyle.italic)),
            titulo(lectura.titulo),
          ]),
        ),
        Text(lectura.cita, textAlign: TextAlign.center, style: base.copyWith(fontWeight: FontWeight.w700, color: rojo)),
        SizedBox(height: 10 * escala),
        for (final (k, p) in lectura.lectura.split('\n\n').indexed)
          Padding(padding: EdgeInsets.only(bottom: 12 * escala), child: _marcar(k + 1, Text(p, style: base))),
      ] else if (letania != null) ...[
        titulo(paso.titulo),
        for (final (k, (c, p)) in letania.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: 4 * escala),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _marcar(
                    2 * k,
                    Text.rich(
                        TextSpan(children: [
                          TextSpan(text: 'C: ', style: TextStyle(color: rojo, fontWeight: FontWeight.w700)),
                          TextSpan(text: c),
                        ]),
                        style: base.copyWith(height: 1.3))),
                Padding(
                  padding: const EdgeInsets.only(left: 18),
                  child:
                      _marcar(2 * k + 1, Text('P: $p', style: base.copyWith(height: 1.3, fontWeight: FontWeight.w700))),
                ),
              ],
            ),
          ),
      ] else ...[
        if (paso.clase == ClasePaso.cruz) rubrica('Agarrando el Crucifijo se besa'),
        if (paso.clase == ClasePaso.credo) titulo('Credo Apostólico'),
        if (paso.clase == ClasePaso.magnificat) ...[
          titulo('Magníficat'),
          Text('Lucas 1:46-55',
              textAlign: TextAlign.center, style: base.copyWith(fontWeight: FontWeight.w700, color: rojo)),
          SizedBox(height: 10 * escala),
        ],
        if (paso.clase == ClasePaso.bendicion) titulo('Bendición'),
        for (final (k, l) in trozosDe(paso).indexed)
          linea(
            k,
            l.voz,
            l.texto,
            // La oración que se repite, más grande
            aumento: paso.clase == ClasePaso.jesus ? 1.28 : 1,
            // El Credo tiene varios párrafos de la misma voz: solo el primero lleva «C:»
            primera: paso.clase != ClasePaso.credo || k == 0 || l.voz == Voz.p,
          ),
      ],
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: contenido),
        ),
      ),
    );
  }
}
