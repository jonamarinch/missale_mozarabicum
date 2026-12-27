import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/widgets/cruz_mozarabe.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:missale_mozarabicum/models/fiesta.dart' as fiesta;
import 'package:missale_mozarabicum/config/textos_portada.dart';
import 'package:missale_mozarabicum/screens/fiesta_screen.dart';
import 'package:missale_mozarabicum/screens/partes_screen.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';
import 'package:missale_mozarabicum/services/dias_breviario.dart';
import 'package:missale_mozarabicum/services/horas.dart';
import 'package:missale_mozarabicum/widgets/settings_botton.dart';
import 'package:missale_mozarabicum/providers/settings_selectors.dart';
import 'package:missale_mozarabicum/providers/calendar_locale_fallback.dart';

/// Fecha elegida en el calendario: al abrir, la próxima celebración
final selectedDateProvider = StateProvider<DateTime>((ref) => proximaCelebracion(DateTime.now()).fecha);

/// Fiesta de la fecha elegida
final fiestaProvider = FutureProvider.autoDispose<fiesta.Fiesta?>((ref) async {
  final date = ref.watch(selectedDateProvider);
  final codigo = codigoDeFecha(date);
  if (codigo == null) return null;
  return fiesta.getFiesta(codigo);
});

/// Fiesta de la fecha elegida en el calendario del breviario, que tiene también días sin misa (24/12/2026)
final fiestaBreviarioProvider = FutureProvider.autoDispose<fiesta.Fiesta?>((ref) async {
  final date = ref.watch(selectedDateProvider);
  final codigo = codigoDelBreviario(date, (await indiceDeHoras()).keys.toSet());
  return codigo == null ? null : fichaDelBreviario(codigo);
});

/// Se elige una celebración en el calendario y se abre su Misa o solo sus lecturas
class CalendarioScreen extends ConsumerWidget {
  final bool soloLecturas;

  /// Días que tienen horas del breviario: si se da, solo se eligen esos y se abren sus horas (24/12/2026)
  final Set<String>? conHoras;

  const CalendarioScreen({super.key, this.soloLecturas = false, this.conHoras});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final fiestaAsync = ref.watch(conHoras != null ? fiestaBreviarioProvider : fiestaProvider);
    final idioma = ref.watch(localeProvider).languageCode;
    final calendarLocale = ref.watch(calendarLocaleForTableCalendarProvider);
    rememberLastValidCalendarLocale(ref);
    final colores = Theme.of(context).colorScheme;

    final horas = conHoras;
    bool esElegible(DateTime d) => (horas == null ? codigoDeFecha(d) : codigoDelBreviario(d, horas)) != null;
    Color colorDe(DateTime d) => horas == null ? colorDeFecha(d) : colorDelBreviario(d, horas);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          conHoras != null
              ? tituloHoras(idioma)
              : soloLecturas
                  ? textosPortada(idioma).lecturas
                  : textosPortada(idioma).liturgia,
          style: const TextStyle(fontFamily: 'Cardo', fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 1.2),
        ),
        actions: const [
          SettingsAppBarButton(),
        ],
      ),
      // Se desplaza si no cabe, y se centra si sobra espacio
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity)),
            child: Center(
              // En pantallas anchas (ordenador) el calendario no se estira de lado a lado
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Separador visual grande con cruz
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Row(
                        children: [
                          Expanded(child: Divider(thickness: 2, color: Color(0xFFc00000), endIndent: 8)),
                          Text('✠', style: TextStyle(fontFamily: fuenteCruz, fontSize: 32, color: Color(0xFFc00000))),
                          Expanded(child: Divider(thickness: 2, color: Color(0xFFc00000), indent: 8)),
                        ],
                      ),
                    ),

                    TableCalendar(
                      locale: calendarLocale,
                      firstDay: DateTime(DateTime.now().year - 1, 1, 1),
                      lastDay: DateTime(DateTime.now().year + 1, 12, 31),
                      focusedDay: selectedDate,
                      selectedDayPredicate: (day) => isSameDay(day, selectedDate),
                      // Solo se pueden tocar las fiestas cargadas
                      enabledDayPredicate: esElegible,
                      onDaySelected: (day, focusedDay) {
                        ref.read(selectedDateProvider.notifier).state = day;
                      },
                      startingDayOfWeek: StartingDayOfWeek.monday,
                      calendarFormat: CalendarFormat.month,
                      // Deja el gesto vertical libre para poder desplazar la pantalla
                      availableGestures: AvailableGestures.horizontalSwipe,
                      availableCalendarFormats: const {CalendarFormat.month: ''},
                      sixWeekMonthsEnforced: true,
                      headerStyle: HeaderStyle(
                        titleCentered: true,
                        titleTextStyle: TextStyle(fontSize: 17, color: colores.onSurface),
                        leftChevronIcon: Icon(Icons.chevron_left, color: colores.onSurface),
                        rightChevronIcon: Icon(Icons.chevron_right, color: colores.onSurface),
                      ),
                      daysOfWeekStyle: DaysOfWeekStyle(
                        weekdayStyle: TextStyle(color: colores.onSurface.withValues(alpha: 0.75)),
                        weekendStyle: TextStyle(color: colores.onSurface.withValues(alpha: 0.6)),
                      ),
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: false,
                        isTodayHighlighted: false,
                        // Los días que no se pueden elegir quedan apagados
                        disabledTextStyle: TextStyle(color: colores.onSurface.withValues(alpha: 0.25)),
                        defaultTextStyle: TextStyle(color: colores.onSurface),
                        weekendTextStyle: TextStyle(color: colores.onSurface),
                        // Domingos de Adviento: en violeta; el elegido, relleno
                        selectedTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                      calendarBuilders: CalendarBuilders(
                        // El día elegido, relleno con el color de su tiempo
                        selectedBuilder: (context, day, focusedDay) =>
                            _Dia(dia: day, color: colorDe(day), elegido: true),
                        defaultBuilder: (context, day, focusedDay) =>
                            esElegible(day) ? _Dia(dia: day, color: colorDe(day)) : null,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Nombre de la fiesta elegida
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 50),
                      child: fiestaAsync.when(
                        data: (f) => Text(
                          f == null ? _elegirTexto(idioma) : f.getNombreForLanguage(idioma),
                          style: const TextStyle(fontSize: 20, fontFamily: 'Cardo'),
                          textAlign: TextAlign.center,
                        ),
                        loading: () => const SizedBox(height: 20),
                        error: (e, _) => Text(
                          _sinConexionTexto(idioma),
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    FractionallySizedBox(
                      widthFactor: 0.5,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFb8aaa1),
                          foregroundColor: Colors.white,
                          elevation: 3,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          textStyle: const TextStyle(
                              fontFamily: 'Cardo', fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 1.1),
                        ),
                        onPressed: fiestaAsync.maybeWhen(
                          data: (f) => f == null
                              ? null
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => conHoras != null
                                            ? PartesScreen(fiesta: f, soloHoras: true)
                                            : soloLecturas
                                                ? FiestaScreen(fiesta: f, soloLecturas: true)
                                                : pantallaDeMisa(f)),
                                  ),
                          orElse: () => null,
                        ),
                        child: Text(_continuarTexto(idioma)),
                      ),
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

  String _elegirTexto(String idioma) {
    switch (idioma) {
      case 'en':
        return 'Choose a celebration';
      case 'la':
        return 'Celebrationem elige';
      default:
        return 'Elige una celebración';
    }
  }

  String _continuarTexto(String idioma) {
    switch (idioma) {
      case 'en':
        return 'Continue';
      case 'la':
        return 'Procedere';
      default:
        return 'Continuar';
    }
  }

  String _sinConexionTexto(String idioma) {
    switch (idioma) {
      case 'en':
        return 'Could not connect. Check your connection and try again.';
      case 'la':
        return 'Conexio deest.';
      default:
        return 'No se ha podido conectar. Comprueba la conexión y vuelve a intentarlo.';
    }
  }
}

/// Día que se puede elegir: un aro del color de su celebración, relleno si es el elegido.
/// El blanco lleva borde gris para que se vea sobre el fondo claro.
class _Dia extends StatelessWidget {
  final DateTime dia;
  final Color color;
  final bool elegido;

  const _Dia({required this.dia, required this.color, this.elegido = false});

  @override
  Widget build(BuildContext context) {
    final blanco = color == colorBlanco;
    final claro = Theme.of(context).brightness == Brightness.light;
    final Color borde, letra;
    if (blanco && claro) {
      borde = elegido ? const Color(0xFF5A534D) : const Color(0xFFB5AFA8);
      letra = const Color(0xFF3A3531);
    } else {
      borde = color;
      letra = elegido ? (blanco ? Colors.black : Colors.white) : color;
    }
    return Center(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: elegido || (blanco && claro) ? color : null,
          border: Border.all(color: borde, width: blanco && claro && elegido ? 3 : 2),
        ),
        child: Text('${dia.day}', style: TextStyle(color: letra, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
