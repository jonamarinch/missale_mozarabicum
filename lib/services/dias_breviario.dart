import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';

/// Días que tienen horas en el breviario de 1502 pero no misa en la app (24/12/2026). Solo se usan en el
/// calendario de la Liturgia de las Horas: el de las misas, el de las lecturas y la próxima celebración
/// siguen saliendo de `celebracionesCercaDe`.
final Map<String, Fiesta> fichasSoloHoras = {
  for (final f in [
    Fiesta(
      codigo: 'san_silvestre',
      nombre_es: 'San Silvestre, papa y confesor',
      nombre_en: 'Saint Sylvester, pope and confessor',
      nombre_la: 'Sancti Silvestri pape et confessoris',
      tiempo: 'nav',
    ),
    Fiesta(
      codigo: 'ayuno_epi1',
      nombre_es: 'Primer día del ayuno de la Epifanía',
      nombre_en: 'First day of the fast of the Epiphany',
      nombre_la: 'Primus dies jejunii Epiphanie',
      tiempo: 'nav',
    ),
    Fiesta(
      codigo: 'ayuno_epi2',
      nombre_es: 'Segundo día del ayuno de la Epifanía',
      nombre_en: 'Second day of the fast of the Epiphany',
      nombre_la: 'Secundus dies jejunii Epiphanie',
      tiempo: 'nav',
    ),
    Fiesta(
      codigo: 'octava_epifania',
      nombre_es: 'Octava de la Epifanía',
      nombre_en: 'Octave of the Epiphany',
      nombre_la: 'In octava Epiphanie',
      tiempo: 'nav',
    ),
  ])
    f.codigo: f
};

/// San Silvestre, el 31 de diciembre, y los dos días de ayuno anteriores a la vigilia de la Epifanía, que
/// es el tercero; el domingo no se ayuna
Map<DateTime, String> _diasSoloHoras(int y) {
  var dia = DateTime(y, 1, DateTime(y, 1, 5).weekday == DateTime.sunday ? 4 : 5);
  DateTime anterior() {
    do {
      dia = masDias(dia, -1);
    } while (dia.weekday == DateTime.sunday);
    return dia;
  }

  final segundo = anterior();
  final primero = anterior();
  return {
    primero: 'ayuno_epi1',
    segundo: 'ayuno_epi2',
    // «In octava Epyphanie Domini omnia dicantur sicut in die» (fol. 334r)
    DateTime(y, 1, 13): 'octava_epifania',
    DateTime(y, 12, 31): 'san_silvestre',
  };
}

/// Los días del breviario cerca de un año. Si un día tiene misa y horas, manda su celebración
Map<DateTime, String> diasDelBreviario(int year, Set<String> conHoras) => {
      for (var y = year - 1; y <= year + 1; y++)
        for (final e in _diasSoloHoras(y).entries)
          if (conHoras.contains(e.value)) e.key: e.value,
      for (final e in celebracionesCercaDe(year).entries)
        if (conHoras.contains(e.value)) e.key: e.value,
    };

/// Código del día en el breviario; null si no tiene horas
String? codigoDelBreviario(DateTime d, Set<String> conHoras) =>
    diasDelBreviario(d.year, conHoras)[DateTime(d.year, d.month, d.day)];

/// Ficha de un día del breviario
Future<Fiesta?> fichaDelBreviario(String codigo) async => fichasSoloHoras[codigo] ?? await getFiesta(codigo);

/// Color de un día del breviario
Color colorDelBreviario(DateTime d, Set<String> conHoras) {
  final codigo = codigoDelBreviario(d, conHoras) ?? '';
  // La octava, con el color de su fiesta
  return colorDeCodigo(codigo == 'octava_epifania' ? 'nav4' : codigo);
}
