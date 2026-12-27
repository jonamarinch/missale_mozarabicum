import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/widgets/cruz_mozarabe.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:missale_mozarabicum/config/textos_portada.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/providers/settings_selectors.dart';
import 'package:missale_mozarabicum/screens/fiesta_screen.dart';
import 'package:missale_mozarabicum/services/dias_breviario.dart';
import 'package:missale_mozarabicum/services/horas.dart';
import 'package:missale_mozarabicum/services/textos_misa.dart';
import 'package:missale_mozarabicum/widgets/settings_botton.dart';

const _cardo = TextStyle(fontFamily: 'Cardo');

/// Las partes de la Misa, en recuadros: preparación, oficio de la Misa y Misa de los fieles
/// (petición del usuario, 12/12/2026)
class PartesScreen extends ConsumerWidget {
  final Fiesta fiesta;

  /// Solo las horas del breviario, sin la misa (24/12/2026)
  final bool soloHoras;

  const PartesScreen({super.key, required this.fiesta, this.soloHoras = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idioma = ref.watch(localeProvider).languageCode;
    final tinta = Theme.of(context).colorScheme.onSurface;
    final partes = soloHoras ? const <ParteMisa>[] : partesDe(fiesta);

    return Scaffold(
      appBar: AppBar(actions: const [SettingsAppBarButton()]),
      body: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: (c.maxHeight - 44).clamp(0.0, double.infinity)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('✠',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: fuenteCruz, fontSize: 32, color: Color(0xFFC00000))),
                    const SizedBox(height: 8),
                    Text(
                      fiesta.getNombreForLanguage(idioma),
                      textAlign: TextAlign.center,
                      style: _cardo.copyWith(fontSize: 26, height: 1.2, fontWeight: FontWeight.w700, color: tinta),
                    ),
                    const SizedBox(height: 28),
                    for (final p in partes) ...[
                      _Parte(
                        nombre: nombreParte(p, idioma),
                        color: colorDeOficio(fiesta.codigo),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => FiestaScreen(fiesta: fiesta, parte: p)),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Las horas del breviario de ese día, si ya están (20/12/2026)
                    FutureBuilder<List<String>>(
                      future: horasDe(fiesta.codigo),
                      builder: (context, s) {
                        final horas = s.data ?? const [];
                        if (horas.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 16),
                            Text(
                              tituloHoras(idioma),
                              textAlign: TextAlign.center,
                              style: _cardo.copyWith(fontSize: 21, fontWeight: FontWeight.w700, color: tinta),
                            ),
                            const SizedBox(height: 16),
                            for (final h in horas) ...[
                              _Parte(
                                nombre: (
                                  titulo: nombreHora(h, idioma, codigo: fiesta.codigo),
                                  detalle: idioma == 'en' ? 'Breviary of 1502' : 'Breviario de 1502',
                                ),
                                color: colorDeOficio(fiesta.codigo),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => FiestaScreen(fiesta: fiesta, hora: h)),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Un recuadro, con una franja del color de la celebración
class _Parte extends StatelessWidget {
  final ({String titulo, String detalle}) nombre;
  final Color color;
  final VoidCallback onTap;

  const _Parte({required this.nombre, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final tinta = Theme.of(context).colorScheme.onSurface;
    final linea = oscuro ? const Color(0xFF8A7767) : const Color(0xFFB08D57);
    return Material(
      color: oscuro ? const Color(0xFF221E1C) : Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: linea)),
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 10,
                decoration: BoxDecoration(color: color, border: Border(right: BorderSide(color: linea))),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 24, 8, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        nombre.titulo.toUpperCase(),
                        style: _cardo.copyWith(
                            fontSize: 18.5,
                            height: 1.25,
                            letterSpacing: 0.5,
                            fontWeight: FontWeight.w700,
                            color: tinta),
                      ),
                      if (nombre.detalle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(nombre.detalle, style: _cardo.copyWith(fontSize: 16, color: tinta.withValues(alpha: 0.7))),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(Icons.chevron_right, color: tinta.withValues(alpha: 0.6)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lo que se abre al elegir una misa: sus partes en recuadros, o directamente sus textos si tiene una sola
/// (el Viernes Santo, sin misa de los fieles; 20/12/2026)
Widget pantallaDeMisa(Fiesta fiesta) {
  final partes = partesDe(fiesta);
  return partes.length == 1 ? FiestaScreen(fiesta: fiesta, parte: partes.single) : PartesScreen(fiesta: fiesta);
}
