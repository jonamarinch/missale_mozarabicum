// Inicio del Santo Rosario de Jesús: se eligen los misterios, o se sigue donde se dejó
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:missale_mozarabicum/rosario/dibujo_rosario.dart';
import 'package:missale_mozarabicum/rosario/pasos_rosario.dart';
import 'package:missale_mozarabicum/rosario/rezo_screen.dart';
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';
import 'package:missale_mozarabicum/widgets/settings_botton.dart';

const _cardo = TextStyle(fontFamily: 'Cardo');

/// Por dónde se iba: serie y paso
typedef Marca = ({SerieMisterios serie, int paso});

class RosarioGuardado {
  static const _claveMarca = 'rosario_marca', _claveFemenino = 'rosario_pecadora';

  static Future<Marca?> leer() async {
    final v = (await SharedPreferences.getInstance()).getString(_claveMarca)?.split(':');
    if (v == null || v.length != 2) return null;
    final serie = series.where((s) => s.codigo == v[0]).firstOrNull;
    final paso = int.tryParse(v[1]);
    if (serie == null || paso == null || paso <= 0 || paso >= pasosDe(serie).length) return null;
    return (serie: serie, paso: paso);
  }

  static Future<void> guardar(SerieMisterios serie, int paso) async =>
      (await SharedPreferences.getInstance()).setString(_claveMarca, '${serie.codigo}:$paso');

  static Future<void> borrar() async => (await SharedPreferences.getInstance()).remove(_claveMarca);

  /// Si se reza «pecadora» en lugar de «pecador»
  static Future<bool> femenino() async => (await SharedPreferences.getInstance()).getBool(_claveFemenino) ?? false;

  static Future<void> guardarFemenino(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_claveFemenino, v);
}

class RosarioScreen extends StatefulWidget {
  const RosarioScreen({super.key});

  @override
  State<RosarioScreen> createState() => _RosarioScreenState();
}

class _RosarioScreenState extends State<RosarioScreen> {
  Marca? _marca;
  bool _femenino = false;

  @override
  void initState() {
    super.initState();
    _leer();
  }

  Future<void> _leer() async {
    final marca = await RosarioGuardado.leer();
    final femenino = await RosarioGuardado.femenino();
    if (!mounted) return;
    setState(() {
      _marca = marca;
      _femenino = femenino;
    });
  }

  Future<void> _rezar(SerieMisterios serie, [int paso = 0]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RezoScreen(serie: serie, inicio: paso, femenino: _femenino)),
    );
    _leer();
  }

  @override
  Widget build(BuildContext context) {
    final tinta = Theme.of(context).colorScheme.onSurface;
    final hoy = serieDelDia(DateTime.now());
    final marca = _marca;

    return Scaffold(
      appBar: AppBar(actions: const [SettingsAppBarButton()]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 190, child: RosarioEntero(rezadas: 0, centro: _CruzCentro())),
                const SizedBox(height: 10),
                Text('Santo Rosario de Jesús',
                    textAlign: TextAlign.center,
                    style: _cardo.copyWith(fontSize: 28, height: 1.15, fontWeight: FontWeight.w700, color: tinta)),
                const SizedBox(height: 4),
                Text('La vida de Cristo, rezada cuenta a cuenta',
                    textAlign: TextAlign.center,
                    style: _cardo.copyWith(
                        fontSize: 17, fontStyle: FontStyle.italic, color: tinta.withValues(alpha: 0.7))),
                const SizedBox(height: 22),
                if (marca != null) ...[
                  _Seguir(marca: marca, onTap: () => _rezar(marca.serie, marca.paso)),
                  const SizedBox(height: 14),
                ],
                // Primero los que tocan hoy
                for (final s in [hoy, ...series.where((s) => s != hoy)]) ...[
                  _Serie(serie: s, hoy: s == hoy, onTap: () => _rezar(s)),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Ten piedad de mí,', style: _cardo.copyWith(fontSize: 16, color: tinta)),
                    const SizedBox(width: 12),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: false, label: Text('pecador')),
                        ButtonSegment(value: true, label: Text('pecadora')),
                      ],
                      selected: {_femenino},
                      onSelectionChanged: (s) {
                        setState(() => _femenino = s.first);
                        RosarioGuardado.guardarFemenino(s.first);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const _ComoSeReza(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CruzCentro extends StatelessWidget {
  const _CruzCentro();

  @override
  Widget build(BuildContext context) => const FittedBox(
      child: Text('✠', style: TextStyle(fontSize: 46, color: Color(0xFFC0392B))));
}

/// Fondo de cada serie: el color de lo que se contempla
Color colorDeSerie(SerieMisterios s) => switch (s.codigo) {
      'gozosos' => const Color(0xFF2F5D8C),
      'dolorosos' => const Color(0xFF8C2F39),
      _ => const Color(0xFF8A6414),
    };

class _Serie extends StatelessWidget {
  final SerieMisterios serie;
  final bool hoy;
  final VoidCallback onTap;

  const _Serie({required this.serie, required this.hoy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final claro = Theme.of(context).brightness == Brightness.light;
    final color = colorDeSerie(serie);
    final tinta = Theme.of(context).colorScheme.onSurface;
    final borde = BorderRadius.circular(18);
    final letra = hoy ? Colors.white : tinta;
    return Material(
      color: hoy ? color : (claro ? Colors.white : const Color(0xFF221E1C)),
      shape: RoundedRectangleBorder(
        borderRadius: borde,
        side: hoy ? BorderSide.none : BorderSide(color: color.withValues(alpha: claro ? 0.55 : 0.9), width: 1.2),
      ),
      child: InkWell(
        borderRadius: borde,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hoy)
                      Text('Para hoy', style: _cardo.copyWith(fontSize: 14.5, color: letra.withValues(alpha: 0.9))),
                    Text(serie.nombre,
                        style: _cardo.copyWith(fontSize: 21, fontWeight: FontWeight.w700, color: letra)),
                    const SizedBox(height: 4),
                    Text(
                      serie.misterios.map((m) => m.titulo).join(' · '),
                      style: _cardo.copyWith(fontSize: 14.5, height: 1.3, color: letra.withValues(alpha: hoy ? 0.9 : 0.7)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: letra.withValues(alpha: 0.8)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Seguir extends StatelessWidget {
  final Marca marca;
  final VoidCallback onTap;

  const _Seguir({required this.marca, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final paso = pasosDe(marca.serie)[marca.paso];
    final donde = paso.numero != null && paso.clase == ClasePaso.jesus
        ? '${paso.parte}, ${paso.numero} de ${paso.de}'
        : '${paso.parte}, ${paso.titulo}';
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      onPressed: onTap,
      icon: const Icon(Icons.play_arrow),
      label: Text('Seguir donde lo dejaste\n${marca.serie.nombre}: $donde',
          style: _cardo.copyWith(fontSize: 16, height: 1.3)),
    );
  }
}

class _ComoSeReza extends StatelessWidget {
  const _ComoSeReza();

  @override
  Widget build(BuildContext context) {
    final colores = ColoresRosario.de(context);
    final estilo = _cardo.copyWith(fontSize: 16, height: 1.35, color: Theme.of(context).colorScheme.onSurface);
    Widget fila(Widget icono, String texto) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 34, height: 24, child: Center(child: icono)),
              const SizedBox(width: 8),
              Expanded(child: Text(texto, style: estilo)),
            ],
          ),
        );
    Widget cuenta(Color c, {bool rezada = false}) =>
        CustomPaint(size: const Size(24, 22), painter: _Muestra(c, rezada ? colores.rezada : null));

    return ExpansionTile(
      shape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 4),
      childrenPadding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      title: Text('Cómo se reza', style: _cardo.copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
      children: [
        fila(Icon(Icons.add, color: colores.pequena), 'En la cruz, la señal de la cruz y el Credo.'),
        fila(cuenta(colores.grande), 'En las cuentas grandes, el Padre nuestro.'),
        fila(cuenta(colores.pequena),
            'En las pequeñas, la oración de Jesús. Se repite despacio, pensando en el misterio que se acaba de leer.'),
        fila(cuenta(colores.pequena, rezada: true), 'Las cuentas con el centro claro ya están rezadas.'),
        fila(const Icon(Icons.record_voice_over_outlined, size: 20),
            'C es quien dirige y P son los que responden. En el segundo y el cuarto misterio se cambian los papeles.'),
        fila(const Icon(Icons.touch_app_outlined, size: 20),
            'Se avanza con el botón de abajo, deslizando el dedo o, en un ordenador, con las flechas o un mando de '
            'presentaciones.'),
      ],
    );
  }
}

class _Muestra extends CustomPainter {
  final Color color;
  final Color? centro;
  _Muestra(this.color, this.centro);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawPath(hexagono(c, 11), Paint()..color = color);
    if (centro != null) canvas.drawPath(hexagono(c, 7), Paint()..color = centro!);
  }

  @override
  bool shouldRepaint(_Muestra o) => o.color != color || o.centro != centro;
}
