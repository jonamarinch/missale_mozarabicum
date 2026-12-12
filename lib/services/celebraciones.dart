import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/services/liturgical_calendar.dart';

/// Color de los domingos de Adviento (violeta)
const Color colorAdviento = Color(0xFF7B5EA7);

/// Color de la Navidad (dorado)
const Color colorNavidad = Color(0xFFB8860B);

/// Color de los mártires (rojo): san Esteban, el 26 de diciembre
const Color colorMartires = Color(0xFFB22222);

/// Blanco: san Juan, que no murió mártir (decisión del usuario, 12/12/2026)
const Color colorBlanco = Color(0xFFFFFFFF);

DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);

/// Celebraciones que se pueden elegir: solo las fiestas cargadas. Los domingos de Adviento (decisión
/// del usuario, 14/11/2026), la Natividad (21/11/2026), san Esteban (30/11/2026)
/// san Juan, los Santos Inocentes y san Clemente (12/12/2026). El cálculo del
/// resto de fiestas está por revisar.
Map<DateTime, String> celebracionesCercaDe(int year) => {
      for (final y in [year - 1, year, year + 1]) ...{
        ...LiturgicalCalendar.domingosAdviento(y),
        // Las fiestas van detrás: si caen en domingo, se celebra la fiesta (decisión del usuario, 12/12/2026).
        // Cuando se carguen los domingos de Cuaresma, esos sí mandan sobre los santos.
        DateTime(y, 11, 23): 'san_clemente',
        DateTime(y, 12, 25): 'nav1',
        DateTime(y, 12, 26): 'nav_esteban',
        DateTime(y, 12, 27): 'nav_juan',
        DateTime(y, 12, 28): 'nav_inocentes',
      },
    };

/// Código de la celebración de un día; null si no hay ninguna cargada
String? codigoDeFecha(DateTime d) => celebracionesCercaDe(d.year)[_dia(d)];

/// Violeta para el Adviento; dorado para la Navidad; rojo para los mártires; blanco para san Juan
Color colorDeCodigo(String codigo) {
  if (const {'nav_esteban', 'nav_inocentes', 'san_clemente'}.contains(codigo)) return colorMartires;
  if (codigo == 'nav_juan') return colorBlanco;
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
