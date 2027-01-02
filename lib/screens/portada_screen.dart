import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:missale_mozarabicum/config/textos_portada.dart';
import 'package:missale_mozarabicum/models/app_settings.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/providers/settings_selectors.dart';
import 'package:missale_mozarabicum/rosario/rosario_screen.dart';
import 'package:missale_mozarabicum/screens/calendario_screen.dart';
import 'package:missale_mozarabicum/screens/fiesta_screen.dart';
import 'package:missale_mozarabicum/screens/partes_screen.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';
import 'package:missale_mozarabicum/services/horas.dart';
import 'package:missale_mozarabicum/widgets/arco_herradura.dart';
import 'package:missale_mozarabicum/widgets/settings_botton.dart';

/// Ficha de la próxima celebración, para la tarjeta de la portada
final _fiestaPorCodigo = FutureProvider.autoDispose.family<Fiesta?, String>((ref, codigo) => getFiesta(codigo));

/// Horas del breviario de la próxima celebración
final _horasPorCodigo = FutureProvider.autoDispose.family<List<String>, String>((ref, codigo) => horasDe(codigo));

const _cardo = TextStyle(fontFamily: 'Cardo');

/// Parte que añade la web de administración a la portada
typedef ParteAdicional = ({IconData icono, String titulo, String detalle, Widget pantalla});

/// Portada: la próxima celebración y las partes de la app (petición del usuario, 12/12/2026)
class PortadaScreen extends ConsumerWidget {
  final List<ParteAdicional> adicionales;

  const PortadaScreen({super.key, this.adicionales = const []});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idioma = ref.watch(localeProvider).languageCode;
    final t = textosPortada(idioma);
    final original = ref.watch(edicionProvider) == edicionOriginal;
    final tinta = Theme.of(context).colorScheme.onSurface;

    void abrir(Widget pantalla) => Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
    // Las horas del breviario: el calendario, solo con los días que las tienen y abierto en el próximo
    Future<void> abrirHoras() async {
      final conHoras = (await indiceDeHoras()).keys.toSet();
      if (!context.mounted) return;
      final dia = proximoDiaConHoras(DateTime.now(), conHoras);
      if (dia != null) ref.read(selectedDateProvider.notifier).state = dia;
      abrir(CalendarioScreen(conHoras: conHoras));
    }

    // Tras elegir en el breviario un día sin misa, el calendario de las misas vuelve a la próxima celebración
    void abrirCalendario(CalendarioScreen calendario) {
      if (codigoDeFecha(ref.read(selectedDateProvider)) == null) ref.invalidate(selectedDateProvider);
      abrir(calendario);
    }

    void pronto(String nombre) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$nombre: ${t.prontoAviso.toLowerCase()}.')));

    final tarjetas = [
      _Tarjeta(
        icono: Icons.menu_book_outlined,
        titulo: t.liturgia,
        detalle: t.liturgiaDetalle,
        onTap: () => abrirCalendario(const CalendarioScreen()),
      ),
      _Tarjeta(
        icono: Icons.schedule,
        titulo: t.breviario,
        detalle: t.breviarioDetalle,
        onTap: abrirHoras,
      ),
      _Tarjeta(
        icono: Icons.auto_stories_outlined,
        titulo: t.lecturas,
        detalle: t.lecturasDetalle,
        onTap: () => abrirCalendario(const CalendarioScreen(soloLecturas: true)),
      ),
      for (final p in adicionales)
        _Tarjeta(icono: p.icono, titulo: p.titulo, detalle: p.detalle, onTap: () => abrir(p.pantalla)),
      _Tarjeta(
        icono: Icons.blur_circular,
        titulo: original ? t.rosarioOriginal : t.rosario,
        detalle: original ? t.rosarioOriginalDetalle : t.rosarioDetalle,
        onTap: () => abrir(const RosarioScreen()),
      ),
      _Tarjeta(
        icono: Icons.school_outlined,
        titulo: t.catecismo,
        detalle: t.pronto,
        pronto: true,
        onTap: () => pronto(t.catecismo),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: ArcoHerradura()),
                      const SizedBox(height: 14),
                      Text(
                        'Missale Mozarabicum',
                        textAlign: TextAlign.center,
                        style: _cardo.copyWith(fontSize: 30, fontWeight: FontWeight.w700, height: 1.15, color: tinta),
                      ),
                      Text(
                        t.subtitulo,
                        textAlign: TextAlign.center,
                        style: _cardo.copyWith(
                            fontSize: 17, fontStyle: FontStyle.italic, color: tinta.withValues(alpha: 0.7)),
                      ),
                      const SizedBox(height: 24),
                      _ProximaCelebracion(idioma: idioma, textos: t),
                      const SizedBox(height: 16),
                      for (var i = 0; i < tarjetas.length; i += 2) ...[
                        if (i > 0) const SizedBox(height: 14),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: tarjetas[i]),
                              // Si son impares, la última ocupa todo el ancho
                              if (i + 1 < tarjetas.length) ...[
                                const SizedBox(width: 14),
                                Expanded(child: tarjetas[i + 1]),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(top: 4, right: 4, child: SettingsAppBarButton()),
          ],
        ),
      ),
    );
  }
}

/// «domingo, 13 de diciembre». Para el latín, solo la fecha en cifras.
String _fechaLarga(DateTime f, String idioma) => switch (idioma) {
      'en' => DateFormat('EEEE, d MMMM', 'en').format(f),
      'la' => '${f.day}. ${f.month}. ${f.year}',
      _ => DateFormat("EEEE, d 'de' MMMM", 'es').format(f),
    };

/// Tarjeta de la próxima celebración, con el color de su tiempo: abre la Misa o las lecturas
class _ProximaCelebracion extends ConsumerWidget {
  final String idioma;
  final TextosPortada textos;

  const _ProximaCelebracion({required this.idioma, required this.textos});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoy = DateTime.now();
    final (:fecha, :codigo) = proximaCelebracion(hoy);
    final fiesta = ref.watch(_fiestaPorCodigo(codigo));
    final horas = ref.watch(_horasPorCodigo(codigo)).valueOrNull ?? const [];
    final dias = diasHasta(hoy, fecha);
    final cuando = dias == 0
        ? textos.hoy
        : dias == 1
            ? textos.manana
            : textos.proxima;
    // Con más de medio año por delante, también el año
    final dia = _fechaLarga(fecha, idioma) + (idioma != 'la' && dias > 180 ? ' ${fecha.year}' : '');

    void abrir(Fiesta f, {bool lecturas = false}) => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => lecturas ? FiestaScreen(fiesta: f, soloLecturas: true) : pantallaDeMisa(f)),
        );

    // En las celebraciones de blanco, tarjeta blanca con letra oscura
    final blanco = colorDeCodigo(codigo) == colorBlanco;
    final letra = blanco ? const Color(0xFF3A3531) : Colors.white;

    final boton = OutlinedButton.styleFrom(
      foregroundColor: letra,
      side: BorderSide(color: letra.withValues(alpha: 0.7)),
      padding: const EdgeInsets.symmetric(vertical: 12),
      textStyle: _cardo.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    );
    final f = fiesta.valueOrNull;

    return Container(
      decoration: BoxDecoration(
        // Un poco más oscuro que el del calendario, para que se lea bien la letra blanca
        color: blanco ? colorBlanco : Color.lerp(colorDeCodigo(codigo), Colors.black, 0.28),
        border: blanco ? Border.all(color: const Color(0xFFB08D57), width: 1.5) : null,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('$cuando · $dia', style: _cardo.copyWith(fontSize: 15, color: letra.withValues(alpha: 0.9))),
          const SizedBox(height: 4),
          fiesta.when(
            data: (f) => Text(
              f?.getNombreForLanguage(idioma) ?? textos.sinConexion,
              style: _cardo.copyWith(fontSize: 22, height: 1.2, fontWeight: FontWeight.w700, color: letra),
            ),
            loading: () => const SizedBox(height: 27),
            error: (_, __) => Text(textos.sinConexion, style: _cardo.copyWith(color: letra)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: boton,
                  onPressed: f == null ? null : () => abrir(f),
                  child: Text(textos.verMisa),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  style: boton,
                  onPressed: f == null ? null : () => abrir(f, lecturas: true),
                  child: Text(textos.verLecturas),
                ),
              ),
            ],
          ),
          if (horas.isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              style: boton,
              onPressed: f == null
                  ? null
                  : () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => PartesScreen(fiesta: f, soloHoras: true))),
              child: Text(textos.verHoras),
            ),
          ],
        ],
      ),
    );
  }
}

/// Una parte de la app. Las que aún no están se ven apagadas, con «Próximamente».
class _Tarjeta extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String detalle;
  final bool pronto;
  final VoidCallback onTap;

  const _Tarjeta({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.onTap,
    this.pronto = false,
  });

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final tinta = Theme.of(context).colorScheme.onSurface;
    final rojo = oscuro ? const Color(0xFFE58A8A) : const Color(0xFFA32A2A);
    final borde = BorderRadius.circular(18);

    return Material(
      color: pronto ? Colors.transparent : (oscuro ? const Color(0xFF221E1C) : Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: borde,
        side: BorderSide(
            color: (oscuro ? const Color(0xFF8A7767) : const Color(0xFFB08D57)).withValues(alpha: pronto ? 0.35 : 0.7)),
      ),
      child: InkWell(
        borderRadius: borde,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, size: 30, color: pronto ? tinta.withValues(alpha: 0.45) : rojo),
              const SizedBox(height: 12),
              Text(
                titulo,
                style: _cardo.copyWith(
                  fontSize: 19,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: tinta.withValues(alpha: pronto ? 0.65 : 1),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                detalle,
                style: _cardo.copyWith(
                  fontSize: 14.5,
                  height: 1.25,
                  fontStyle: pronto ? FontStyle.italic : null,
                  color: tinta.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
