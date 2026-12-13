import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/services/liturgical_calendar.dart';

/// Color de los domingos de Adviento (violeta)
const Color colorAdviento = Color(0xFF7B5EA7);

/// Color de la Navidad (dorado)
const Color colorNavidad = Color(0xFFB8860B);

/// Color de los mártires (rojo): san Esteban, el 26 de diciembre
const Color colorMartires = Color(0xFFB22222);

/// Blanco: san Juan, que no murió mártir, la Anunciación y las fiestas del 1 al 6 de enero, salvo el
/// ayuno de la Epifanía, en morado (decisión del usuario, 12/12/2026)
const Color colorBlanco = Color(0xFFFFFFFF);

DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);

/// Del 1 al 6 de enero, con las reglas que dio el usuario (12/12/2026): el domingo antes de la Epifanía
/// es el que cae entre el 2 y el 5 (si el 1 es domingo, su misa pasa al día 2), y el ayuno es el 5, o el
/// sábado 4 si el 5 es domingo. La Epifanía no se traslada nunca.
Map<DateTime, String> _principioDeEnero(int y) => {
      if (DateTime(y, 1, 1).weekday == DateTime.sunday) DateTime(y, 1, 2): 'nav3',
      for (var d = 2; d <= 5; d++)
        if (DateTime(y, 1, d).weekday == DateTime.sunday) DateTime(y, 1, d): 'nav3',
      DateTime(y, 1, 1): 'nav2',
      DateTime(y, 1, DateTime(y, 1, 5).weekday == DateTime.sunday ? 4 : 5): 'nav_ayuno',
      DateTime(y, 1, 6): 'nav4',
    };

/// Una fiesta que cae en domingo de Adviento pasa al día siguiente: los domingos principales no ceden (Regla del
/// Breviario de 1502: «mutetur festum et alia die sequenti celebretur»; decisión del usuario, 13/12/2026). En los
/// domingos corrientes se celebra la fiesta. Con los domingos de Cuaresma habrá que hacer lo mismo.
DateTime _trasladada(DateTime fiesta) => LiturgicalCalendar.domingosAdviento(fiesta.year).containsKey(fiesta)
    ? DateTime(fiesta.year, fiesta.month, fiesta.day + 1)
    : fiesta;

/// Celebraciones que se pueden elegir: solo las fiestas cargadas. Los domingos de Adviento (decisión
/// del usuario, 14/11/2026), la Natividad (21/11/2026), san Esteban (30/11/2026)
/// san Juan, los Santos Inocentes, san Clemente, la Anunciación y del 1 al 6 de enero (12/12/2026). El cálculo del
/// resto de fiestas está por revisar.
Map<DateTime, String> celebracionesCercaDe(int year) => {
      for (final y in [year - 1, year, year + 1]) ...{
        ...LiturgicalCalendar.domingosAdviento(y),
        _trasladada(DateTime(y, 11, 23)): 'san_clemente',
        _trasladada(DateTime(y, 12, 18)): 'san_anunciacion',
        DateTime(y, 12, 25): 'nav1',
        DateTime(y, 12, 26): 'nav_esteban',
        DateTime(y, 12, 27): 'nav_juan',
        DateTime(y, 12, 28): 'nav_inocentes',
        ..._principioDeEnero(y),
      },
    };

/// Código de la celebración de un día; null si no hay ninguna cargada
String? codigoDeFecha(DateTime d) => celebracionesCercaDe(d.year)[_dia(d)];

/// Violeta para el Adviento; dorado para la Navidad; rojo para los mártires; blanco para san Juan,
/// la Anunciación y principios de enero
Color colorDeCodigo(String codigo) {
  if (const {'nav_esteban', 'nav_inocentes', 'san_clemente'}.contains(codigo)) return colorMartires;
  if (const {'nav_juan', 'san_anunciacion', 'nav2', 'nav3', 'nav4'}.contains(codigo)) return colorBlanco;
  if (codigo == 'nav_ayuno') return colorAdviento;
  return codigo.startsWith('nav') ? colorNavidad : colorAdviento;
}

Color colorDeFecha(DateTime d) => colorDeCodigo(codigoDeFecha(d) ?? '');

/// Primera celebración cargada igual o posterior a un día
({DateTime fecha, String codigo}) proximaCelebracion(DateTime desde) {
  final hoy = _dia(desde);
  final todas = celebracionesCercaDe(hoy.year);
  final fecha = (todas.keys.where((d) => !d.isBefore(hoy)).toList()..sort()).first;
  return (fecha: fecha, codigo: todas[fecha]!);
}

/// Días de calendario entre dos fechas (sin que el cambio de hora descuente uno)
int diasHasta(DateTime desde, DateTime hasta) =>
    DateTime.utc(hasta.year, hasta.month, hasta.day).difference(DateTime.utc(desde.year, desde.month, desde.day)).inDays;
