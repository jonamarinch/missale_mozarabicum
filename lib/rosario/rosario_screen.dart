// Inicio del Santo Rosario de Jesús: se eligen los misterios, o se sigue donde se dejó
import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/widgets/cruz_mozarabe.dart';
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
  static const _claveMarca = 'rosario_marca_2';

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
}

class RosarioScreen extends StatefulWidget {
  const RosarioScreen({super.key});

  @override
  State<RosarioScreen> createState() => _RosarioScreenState();
}

class _RosarioScreenState extends State<RosarioScreen> {
  Marca? _marca;

  @override
  void initState() {
    super.initState();
    _leer();
  }

  Future<void> _leer() async {
    final marca = await RosarioGuardado.leer();
    if (!mounted) return;
    setState(() => _marca = marca);
  }

  Future<void> _rezar(SerieMisterios serie, [int paso = 0]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RezoScreen(serie: serie, inicio: paso)),
    );
    _leer();
  }

  @override
  Widget build(BuildContext context) {
    final tinta = Theme.of(context).colorScheme.onSurface;
    final marca = _marca;
    final hoy = serieDelDia(DateTime.now());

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
                const SizedBox(height: 22),
                // El que corresponde a hoy, arriba del todo
                _Serie(serie: hoy, hoy: true, onTap: () => _rezar(hoy)),
                const SizedBox(height: 14),
                if (marca != null) ...[
                  _Seguir(marca: marca, onTap: () => _rezar(marca.serie, marca.paso)),
                  const SizedBox(height: 14),
                ],
                for (final s in series.where((s) => s != hoy)) ...[
                  _Serie(serie: s, onTap: () => _rezar(s)),
                  const SizedBox(height: 14),
                ],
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
      child: Text('✠', style: TextStyle(fontFamily: fuenteCruz, fontSize: 46, color: Color(0xFFC0392B))));
}

/// Fondo de cada serie: el color de lo que se contempla
Color colorDeSerie(SerieMisterios s) => switch (s.codigo) {
      'gozosos' => const Color(0xFF2F5D8C),
      'dolorosos' => const Color(0xFF8C2F39),
      _ => const Color(0xFF8A6414),
    };

class _Serie extends StatelessWidget {
  final SerieMisterios serie;

  /// Los que corresponden al día de hoy: en su color; los demás, solo con el borde
  final bool hoy;
  final VoidCallback onTap;

  const _Serie({required this.serie, required this.onTap, this.hoy = false});

  @override
  Widget build(BuildContext context) {
    final color = colorDeSerie(serie);
    final borde = BorderRadius.circular(18);
    final claro = Theme.of(context).brightness == Brightness.light;
    final letra = hoy ? Colors.white : Theme.of(context).colorScheme.onSurface;
    return Material(
      color: hoy ? color : (claro ? Colors.white : const Color(0xFF221E1C)),
      shape: RoundedRectangleBorder(
        borderRadius: borde,
        side: hoy ? BorderSide.none : BorderSide(color: color.withValues(alpha: claro ? 0.6 : 1), width: 1.3),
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
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(children: [
                          const Icon(Icons.star, size: 17, color: Color(0xFFFFD98A)),
                          const SizedBox(width: 6),
                          Text('Recomendado para hoy', style: _cardo.copyWith(fontSize: 15, color: letra)),
                        ]),
                      ),
                    Text(serie.nombre, style: _cardo.copyWith(fontSize: 21, fontWeight: FontWeight.w700, color: letra)),
                    const SizedBox(height: 4),
                    Text(
                      serie.misterios.map((m) => m.titulo).join(' · '),
                      style: _cardo.copyWith(fontSize: 14.5, height: 1.3, color: letra.withValues(alpha: 0.9)),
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
    final donde = paso.numero != null
        ? '${paso.parte}, ${paso.numero} de ${paso.de}'
        : paso.parte == paso.titulo
            ? paso.titulo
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
