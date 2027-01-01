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

/// Verde: los domingos corrientes (después de la octava de Epifanía y después de Pentecostés)
const Color colorOrdinario = Color(0xFF3B7A3B);

/// Negro: el Viernes Santo, con casulla negra (misal, pág. 172; 20/12/2026)
const Color colorNegro = Color(0xFF2B2B2B);

DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);

/// Un día más n días de calendario (sin que el cambio de hora lo desplace)
DateTime masDias(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Domingo de Pascua (cómputo gregoriano)
DateTime pascuaDe(int y) {
  final a = y % 19,
      b = y ~/ 100,
      c = y % 100,
      d = b ~/ 4,
      e = b % 4,
      f = (b + 8) ~/ 25,
      g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30,
      i = c ~/ 4,
      k = c % 4,
      l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  return DateTime(
      y, (h + l - 7 * m + 114) ~/ 31, ((h + l - 7 * m + 114) % 31) + 1);
}

/// Domingos después de la octava de Epifanía (Missale mixtum, págs. 64-88): desde el primer domingo después del
/// 13 de enero, `dep1`, `dep2`…, hasta el domingo antes de Ceniza, que es siempre `dep9` (el misal trae ocho
/// domingos y el de antes de Ceniza; los años cortos se omiten los últimos).
Map<DateTime, String> _despuesDeEpifania(int y) {
  final antesDeCeniza = masDias(pascuaDe(y), -49);
  final r = <DateTime, String>{antesDeCeniza: 'dep9'};
  var d = DateTime(y, 1, 14);
  while (d.weekday != DateTime.sunday) {
    d = DateTime(y, 1, d.day + 1);
  }
  for (var n = 1; n <= 8 && d.isBefore(antesDeCeniza); n++) {
    r[d] = 'dep$n';
    d = masDias(d, 7);
  }
  return r;
}

/// Domingos de Cuaresma (Missale mixtum, págs. 94-160): del primero, seis semanas antes de Pascua, al quinto,
/// dos semanas antes; el sexto es el de Ramos (págs. 148-157), con la bendición de los ramos y la procesión.
Map<DateTime, String> _cuaresma(int y) => {
      for (var n = 1; n <= 5; n++) masDias(pascuaDe(y), -7 * (7 - n)): 'cua$n',
      masDias(pascuaDe(y), -7): 'cua_ramos',
    };

/// Domingos de Pascua (Missale mixtum, págs. 194-249): el de Resurrección y los cinco siguientes
Map<DateTime, String> _pascua(int y) => {
      for (var n = 1; n <= 6; n++) masDias(pascuaDe(y), 7 * (n - 1)): 'pas$n',
      // Ascensión (jueves, a los 40 días), el domingo siguiente y Pentecostés (págs. 249-262)
      masDias(pascuaDe(y), 39): 'pas7',
      masDias(pascuaDe(y), 42): 'pas8',
      masDias(pascuaDe(y), 49): 'pen1',
    };

/// Domingos después de Pentecostés (Missale mixtum, págs. 262-280): del primero al séptimo, y el Corpus Christi
/// (jueves después de la Santísima Trinidad, a los 60 días de Pascua)
Map<DateTime, String> _despuesDePentecostes(int y) => {
      for (var n = 1; n <= 7; n++) masDias(pascuaDe(y), 49 + 7 * n): 'dpe$n',
      masDias(pascuaDe(y), 60): 'dpe_cc',
    };

/// Los domingos corrientes que siguen al séptimo después de Pentecostés, hasta el Adviento: «si… voluerint recitare
/// officium dominicale: dicant de dominicis preteritis, scilicet post sanctum Pentecosten» (Breviario de 1502, fol.
/// 256r; Lesley lo recuerda en la nota a la pág. 263). Se repiten del segundo al séptimo, por su orden. Lo que el libro dice
/// del oficio se aplica también a la misa. `dpe3_rep` es `dpe3` con otro nombre (`getFiesta`). Ceden ante los santos.
Map<DateTime, String> _domingosRepetidos(int y) {
  final adviento = LiturgicalCalendar.domingosAdviento(y).keys.reduce((a, b) => a.isBefore(b) ? a : b);
  final dias = <DateTime, String>{};
  var d = masDias(pascuaDe(y), 49 + 7 * 8);
  for (var n = 0; d.isBefore(adviento); n++, d = masDias(d, 7)) {
    dias[d] = 'dpe${n % 6 + 2}_rep';
  }
  return dias;
}

/// Del 1 al 6 de enero, con las reglas que dio el usuario (12/12/2026): el domingo antes de la Epifanía
/// es el que cae entre el 2 y el 5 (si el 1 es domingo, su misa pasa al día 2), y el ayuno es el 5, o el
/// sábado 4 si el 5 es domingo. La Epifanía no se traslada nunca.
Map<DateTime, String> _principioDeEnero(int y) => {
      if (DateTime(y, 1, 1).weekday == DateTime.sunday)
        DateTime(y, 1, 2): 'nav3',
      for (var d = 2; d <= 5; d++)
        if (DateTime(y, 1, d).weekday == DateTime.sunday)
          DateTime(y, 1, d): 'nav3',
      DateTime(y, 1, 1): 'nav2',
      DateTime(y, 1, DateTime(y, 1, 5).weekday == DateTime.sunday ? 4 : 5):
          'nav_ayuno',
      DateTime(y, 1, 6): 'nav4',
    };

/// Domingo dentro de la octava de la Epifanía (del 7 al 13 de enero; 26/12/2026). Ni el misal ni el breviario traen
/// un oficio propio para él (nota de Lesley a la pág. 67). La Regla del Breviario de 1502 manda que los días de una
/// octava sin fiesta sean de la solemnidad, así que se repite la misa de la Epifanía. Si ese día hay misa de un santo,
/// se dice la del santo. `nav4_octava` es `nav4` con otro nombre (`getFiesta`).
Map<DateTime, String> _octavaDeEpifania(int y) => {
      for (var d = 7; d <= 13; d++)
        if (DateTime(y, 1, d).weekday == DateTime.sunday) DateTime(y, 1, d): 'nav4_octava',
    };

/// Ferias del Missale mixtum (20/12/2026): el Miércoles de Ceniza (págs. 89-98), los miércoles y viernes de Cuaresma (págs. 99-160), el Miércoles Santo,
/// la semana de Pascua (págs. 198-217) y la vigilia de Pentecostés. En esos días no se celebra el santo.
Map<DateTime, String> _ferias(int y) {
  final pascua = pascuaDe(y);
  return {
    for (var n = 1; n <= 5; n++) ...{
      masDias(pascua, -7 * (7 - n) + 3): 'cua${n}_mie',
      masDias(pascua, -7 * (7 - n) + 5): 'cua${n}_vie',
    },
    masDias(pascua, -46): 'cua_ceniza',
    masDias(pascua, -4): 'cua_mie_santo',
    masDias(pascua, -3): 'cua_jueves_santo',
    masDias(pascua, -2): 'cua_viernes_santo',
    masDias(pascua, -1): 'pas_vigilia',
    masDias(pascua, 1): 'pas1_lun',
    masDias(pascua, 2): 'pas1_mar',
    masDias(pascua, 3): 'pas1_mie',
    masDias(pascua, 4): 'pas1_jue',
    masDias(pascua, 5): 'pas1_vie',
    masDias(pascua, 6): 'pas1_sab',
    masDias(pascua, 48): 'pen_vigilia',
  };
}

/// Ayuno de las calendas de noviembre (misal, págs. 279-283): el breviario de 1502 (fol. 263r) lo pone «tribus
/// diebus ante festum sancti martini», del 8 al 10 de noviembre, y su domingo antes es el que cae del 2 al 7. Los
/// santos de esos días se siguen celebrando (20/12/2026).
Map<DateTime, String> _ayunoDeNoviembre(int y) => {
      for (var d = 2; d <= 7; d++)
        if (DateTime(y, 11, d).weekday == DateTime.sunday)
          DateTime(y, 11, d): 'dpe_ante_ayuno',
      for (var d = 8; d <= 10; d++) DateTime(y, 11, d): 'ayuno_nov',
    };

/// Una fiesta que cae en domingo de Adviento pasa al día siguiente: los domingos principales no ceden (Regla del
/// Breviario de 1502: «mutetur festum et alia die sequenti celebretur»; decisión del usuario, 13/12/2026). En los
/// domingos corrientes se celebra la fiesta. Igual en el domingo antes de Ceniza, en los de Cuaresma y en los de
/// Pascua, la Ascensión y Pentecostés.
DateTime _trasladada(DateTime fiesta) =>
    LiturgicalCalendar.domingosAdviento(fiesta.year).containsKey(fiesta) ||
            _cuaresma(fiesta.year).containsKey(fiesta) ||
            fiesta == masDias(pascuaDe(fiesta.year), -49) ||
            _pascua(fiesta.year).containsKey(fiesta)
        ? DateTime(fiesta.year, fiesta.month, fiesta.day + 1)
        : fiesta;

/// La misma regla, para los santos que solo están en el breviario
DateTime diaDeLaFiesta(DateTime fiesta) => _trasladada(fiesta);

/// Celebraciones que se pueden elegir: solo las fiestas cargadas. Los domingos de Adviento (decisión
/// del usuario, 14/11/2026), la Natividad (21/11/2026), san Esteban (30/11/2026)
/// san Juan, los Santos Inocentes, san Clemente, la Anunciación y del 1 al 6 de enero (12/12/2026). El cálculo del
/// resto de fiestas está por revisar.
Map<DateTime, String> celebracionesCercaDe(int year) => {
      for (final y in [year - 1, year, year + 1]) ...{
        ...LiturgicalCalendar.domingosAdviento(y),
        DateTime(y, 12, 25): 'nav1',
        DateTime(y, 12, 26): 'nav_esteban',
        DateTime(y, 12, 27): 'nav_juan',
        DateTime(y, 12, 28): 'nav_inocentes',
        DateTime(y, 12, 29): 'nav_santiago',
        ..._octavaDeEpifania(y),
        ..._despuesDeEpifania(y),
        ..._cuaresma(y),
        ..._pascua(y),
        ..._despuesDePentecostes(y),
        ..._domingosRepetidos(y),
        ..._principioDeEnero(y),
        // Santos del verano y el otoño: van detrás de los domingos después de Pentecostés porque, si caen en
        // domingo corriente, se celebra el santo (decisión del usuario, 12/12/2026)
        // Santos que el misal manda decir por un común: ceden ante los santos propios (20/12/2026)
        ..._ayunoDeNoviembre(y),
        ..._santosPorComun(y),
        _trasladada(DateTime(y, 11, 23)): 'san_clemente',
        // Si San Saturnino pasa al lunes 30, que es San Andrés, pasa un día más
        (_trasladada(DateTime(y, 11, 29)) == DateTime(y, 11, 30)
            ? DateTime(y, 12, 1)
            : _trasladada(DateTime(y, 11, 29))): 'san_saturnino',
        _trasladada(DateTime(y, 11, 30)): 'san_andres',
        _trasladada(DateTime(y, 12, 10)): 'san_eulalia',
        _trasladada(DateTime(y, 12, 21)): 'san_tomas',
        _trasladada(DateTime(y, 12, 18)): 'san_anunciacion',
        ..._santosDelAno(y),
        ..._ferias(y),
      },
    };

/// Santos con fecha fija fuera de Adviento y Navidad (Missale mixtum, santoral). Si uno cae en domingo de Cuaresma o
/// de Pascua, en la Ascensión o el día del Corpus Christi, pasa al día siguiente.
Map<DateTime, String> _santosDelAno(int y) {
  final corpus = masDias(pascuaDe(y), 60);
  DateTime dia(int m, int d) {
    final f = _trasladada(DateTime(y, m, d));
    return f == corpus ? DateTime(f.year, f.month, f.day + 1) : f;
  }

  return {
    dia(1, 7): 'san_julian_basilisa',
    dia(1, 21): 'san_ines',
    dia(1, 22): 'san_vicente',
    dia(2, 2): 'san_purificacion',
    dia(2, 5): 'san_agueda',
    dia(2, 22): 'san_catedra_pedro',
    // En los bisiestos, el 25: «in sequenti die celebret» (calendario del Breviario de 1502, imagen 10)
    dia(2, DateTime(y, 2, 29).month == 2 ? 25 : 24): 'san_matias',
    dia(5, 3): 'san_cruz_mayo',
    dia(6, 24): 'san_juan_bautista',
    dia(6, 29): 'san_pedro_pablo',
    dia(7, 19): 'san_justa_rufina',
    dia(7, 22): 'san_magdalena',
    dia(8, 10): 'san_lorenzo',
    dia(8, 15): 'san_asuncion',
    dia(8, 24): 'san_bartolome',
    dia(8, 25): 'san_genesio',
    dia(8, 29): 'san_degollacion',
    dia(9, 8): 'san_natividad_virgen',
    dia(9, 14): 'san_exaltacion_cruz',
    // San Cipriano es el 14 (notas de Lesley a la pág. 379), el día de la Exaltación de la Cruz: pasa al 15
    dia(9, 15): 'san_cipriano',
    dia(9, 21): 'san_mateo',
    dia(9, 27): 'san_cosme_damian',
    dia(9, 28): 'san_fausto',
    dia(9, 29): 'san_miguel',
    dia(10, 28): 'san_simon_judas',
    dia(11, 1): 'san_todos_santos',
    dia(7, 24): 'san_cristina',
    dia(8, 6): 'san_justo_pastor',
    dia(10, 23): 'san_servando_german',
    dia(11, 11): 'san_martin',
    dia(11, 16): 'san_sperato',
    dia(11, 17): 'san_acisclo',
    dia(11, 18): 'san_roman',
    dia(1, 24): 'san_babiles',
    dia(1, 28): 'san_tirso',
    dia(2, 16): 'san_fructuoso',
    dia(3, 3): 'san_emeterio_celedonio',
    dia(5, 15): 'san_torcuato',
    dia(6, 17): 'san_adrian_natalia',
    dia(7, 12): 'san_marciana',
    dia(7, 29): 'san_felix',
    dia(1, 8): 'san_luciano',
    dia(2, 12): 'san_eulalia_barcelona',
    dia(1, 20): 'san_fabian_sebastian',
    dia(7, 27): 'san_cristobal',
    // Si Santa Cecilia cae en domingo de Adviento y pasa al lunes 23, que es San Clemente, pasa un día más
    (dia(11, 22) == DateTime(y, 11, 23) ? DateTime(y, 11, 24) : dia(11, 22)):
        'san_cecilia',
  };
}

/// Código de la celebración de un día; null si no hay ninguna cargada
String? codigoDeFecha(DateTime d) => celebracionesCercaDe(d.year)[_dia(d)];

/// Violeta para el Adviento, la Cuaresma (con Ramos y Jueves Santo) y los ayunos: Lesley (nota a la pág. 190)
/// dice que en Cuaresma y en los días de ayuno los ornamentos eran negros, «que ahora son violetas»; negro el
/// Viernes Santo; dorado para la Navidad; rojo para los mártires (también las vírgenes mártires), los apóstoles,
/// la Cruz y Pentecostés; blanco para los demás santos (confesores, vírgenes, la Virgen, ángeles) y la Pascua.
/// El violeta no es nunca el color de un santo: antes del 20/12/2026 los santos que no estaban en ninguna lista
/// caían en el color por defecto, violeta, por error.
Color colorDeCodigo(String codigo) {
  if (codigo == 'cua_viernes_santo') return colorNegro;
  if (const {
    'nav_esteban',
    'nav_inocentes',
    'san_clemente',
    'pen1',
    'pen_vigilia',
    'san_saturnino',
    'san_andres',
    'san_eulalia',
    'san_tomas',
    'nav_santiago',
    'san_pedro_pablo',
    'san_lorenzo',
    'san_cruz_mayo',
    'san_matias',
    'san_bartolome',
    'san_mateo',
    'san_simon_judas',
    'san_justa_rufina',
    'san_degollacion',
    'san_cecilia',
    'san_vicente',
    'san_agueda',
    'san_exaltacion_cruz',
    'san_cipriano',
    'san_julian_basilisa',
    'san_ines',
    'san_cosme_damian',
    'san_justo_pastor',
    'san_servando_german',
    'san_acisclo',
    'san_cristina',
    'san_fausto',
    'san_roman',
    'san_sperato',
    'san_genesio',
    'san_babiles',
    'san_tirso',
    'san_fructuoso',
    'san_emeterio_celedonio',
    'san_adrian_natalia',
    'san_marciana',
    'san_felix',
    'san_luciano',
    'san_eulalia_barcelona',
    'san_fabian_sebastian',
    'san_cristobal',
    'san_ciro_juan',
    'san_tiburcio_valeriano',
    'san_gordiano_epimaco',
    'san_nereo_aquileo',
    'san_victor_corona',
    'san_marcelino_pedro',
    'san_primo_feliciano',
    'san_basilides',
    'san_vito_modesto',
    'san_quirico_julita',
    'san_gervasio_protasio',
    'san_juan_pablo',
    'san_proceso_martiniano',
    'san_siete_hermanos',
    'san_nazario_celso',
    'san_abdon_senen',
    'san_macabeos',
    'san_ciriaco_largo',
    'san_felix_adaucto',
    'san_vicente_leto',
    'san_mauricio',
    'san_cuatro_coronados',
    'san_clementino_teodoro',
    'san_vital_agricola',
    'san_felix_pincis',
    'san_valentin',
    'san_eduardo',
    'san_victor_braga',
    'san_jorge',
    'san_cleto',
    'san_vital',
    'san_pedro_martir',
    'san_quiriaco',
    'san_agapito',
    'san_rufo',
    'san_antonino',
    'san_marcelo',
    'san_nicomedes',
    'san_teodoro',
    'san_prisca',
    'san_dorotea',
    'san_apolonia',
    'san_potenciana',
    'san_margarita',
    'san_eufemia',
    'san_catalina',
    'san_barbara',
    'san_marcelo_papa',
    'san_policarpo',
    'san_valero',
    'san_ignacio',
    'san_blas',
    'san_urbano',
    'san_apolinar',
    'san_leodegario',
    'san_eugenio',
    'san_caprasio',
    'san_quintin',
    'san_adrian'
  }.contains(codigo)) {
    return colorMartires;
  }
  if (const {
        'nav_juan',
        'san_anunciacion',
        'nav2',
        'nav3',
        'nav4',
        'nav4_octava',
        'dpe_cc',
        'san_juan_bautista',
        'san_asuncion',
        'san_todos_santos',
        'san_purificacion',
        'san_catedra_pedro',
        'san_natividad_virgen',
        'san_miguel',
        'san_magdalena'
      }.contains(codigo) ||
      codigo.startsWith('pas')) {
    return colorBlanco;
  }
  // Los demás santos (confesores, vírgenes) van en blanco; los mártires están arriba, en rojo (20/12/2026)
  if (codigo.startsWith('san_')) return colorBlanco;
  if (codigo == 'nav_ayuno' || codigo.startsWith('cua')) return colorAdviento;
  if (codigo.startsWith('dep') || codigo.startsWith('dpe'))
    return colorOrdinario;
  return codigo.startsWith('nav') ? colorNavidad : colorAdviento;
}

Color colorDeFecha(DateTime d) => colorDeCodigo(codigoDeFecha(d) ?? '');

/// Primera celebración cargada igual o posterior a un día
({DateTime fecha, String codigo}) proximaCelebracion(DateTime desde) {
  final hoy = _dia(desde);
  final todas = celebracionesCercaDe(hoy.year);
  final fecha =
      (todas.keys.where((d) => !d.isBefore(hoy)).toList()..sort()).first;
  return (fecha: fecha, codigo: todas[fecha]!);
}

/// Días de calendario entre dos fechas (sin que el cambio de hora descuente uno)
int diasHasta(DateTime desde, DateTime hasta) =>
    DateTime.utc(hasta.year, hasta.month, hasta.day)
        .difference(DateTime.utc(desde.year, desde.month, desde.day))
        .inDays;

/// Santos que el misal manda decir enteros por un común («Omnia dicantur unius Confessoris…»), generados con
/// src/misal1755/santos_por_comun.py (20/12/2026). Se trasladan como los demás santos y ceden ante los propios; en
/// Semana Santa y en la semana de Pascua no se celebran.
Map<DateTime, String> _santosPorComun(int y) {
  final corpus = masDias(pascuaDe(y), 60);
  final ramos = masDias(pascuaDe(y), -7);
  final finPascua = masDias(pascuaDe(y), 7);
  DateTime dia(int m, int d) {
    final f = _trasladada(DateTime(y, m, d));
    return f == corpus ? DateTime(f.year, f.month, f.day + 1) : f;
  }

  final santos = <DateTime, String>{
    dia(1, 15): 'san_pablo_ermitano',
    dia(1, 17): 'san_antonio_abad',
    dia(1, 27): 'san_juan_crisostomo',
    dia(3, 7): 'san_tomas_aquino',
    dia(3, 12): 'san_gregorio_magno',
    dia(3, 13): 'san_leandro',
    dia(3, 17): 'san_patricio',
    dia(3, 19): 'san_jose',
    dia(3, 20): 'san_cutberto',
    dia(3, 21): 'san_benito',
    dia(4, 4): 'san_isidoro',
    dia(4, 16): 'san_fructuoso_braga',
    dia(5, 2): 'san_atanasio',
    dia(5, 9): 'san_gregorio_nacianceno',
    dia(5, 26): 'san_agustin_canterbury',
    dia(5, 28): 'san_german_paris',
    dia(6, 13): 'san_antonio_padua',
    dia(6, 14): 'san_basilio',
    dia(6, 28): 'san_leon_papa',
    dia(6, 30): 'san_marcial',
    dia(7, 17): 'san_alejo',
    dia(7, 31): 'san_german_auxerre',
    dia(8, 2): 'san_pedro_osma',
    dia(8, 4): 'san_domingo',
    dia(8, 14): 'san_eusebio_presbitero',
    dia(8, 20): 'san_bernardo',
    dia(8, 28): 'san_agustin',
    dia(9, 30): 'san_jeronimo',
    dia(10, 4): 'san_francisco',
    dia(10, 18): 'san_lucas',
    dia(10, 25): 'san_frutos',
    dia(11, 12): 'san_millan',
    dia(11, 13): 'san_bricio',
    dia(12, 1): 'san_eloy',
    dia(12, 6): 'san_nicolas',
    dia(1, 31): 'san_ciro_juan',
    dia(4, 14): 'san_tiburcio_valeriano',
    dia(5, 10): 'san_gordiano_epimaco',
    dia(5, 12): 'san_nereo_aquileo',
    dia(5, 14): 'san_victor_corona',
    dia(6, 2): 'san_marcelino_pedro',
    dia(6, 9): 'san_primo_feliciano',
    dia(6, 12): 'san_basilides',
    dia(6, 15): 'san_vito_modesto',
    dia(6, 16): 'san_quirico_julita',
    dia(6, 19): 'san_gervasio_protasio',
    dia(6, 26): 'san_juan_pablo',
    dia(7, 2): 'san_proceso_martiniano',
    dia(7, 10): 'san_siete_hermanos',
    dia(7, 28): 'san_nazario_celso',
    dia(7, 30): 'san_abdon_senen',
    dia(8, 1): 'san_macabeos',
    dia(8, 8): 'san_ciriaco_largo',
    dia(8, 30): 'san_felix_adaucto',
    dia(9, 1): 'san_vicente_leto',
    dia(9, 22): 'san_mauricio',
    dia(11, 8): 'san_cuatro_coronados',
    dia(11, 14): 'san_clementino_teodoro',
    dia(11, 27): 'san_vital_agricola',
    dia(1, 14): 'san_felix_pincis',
    dia(2, 14): 'san_valentin',
    dia(3, 18): 'san_eduardo',
    dia(4, 12): 'san_victor_braga',
    dia(4, 23): 'san_jorge',
    dia(4, 26): 'san_cleto',
    dia(4, 28): 'san_vital',
    dia(4, 29): 'san_pedro_martir',
    dia(5, 4): 'san_quiriaco',
    dia(8, 18): 'san_agapito',
    dia(8, 27): 'san_rufo',
    dia(9, 2): 'san_antonino',
    dia(9, 4): 'san_marcelo',
    dia(9, 15): 'san_nicomedes',
    dia(11, 9): 'san_teodoro',
    dia(1, 18): 'san_prisca',
    dia(1, 30): 'san_batilde',
    dia(2, 6): 'san_dorotea',
    dia(2, 9): 'san_apolonia',
    dia(4, 2): 'san_teodosia',
    dia(5, 7): 'san_domitila',
    dia(5, 19): 'san_potenciana',
    dia(6, 20): 'san_florentina',
    dia(7, 18): 'san_marina',
    dia(7, 20): 'san_margarita',
    dia(7, 21): 'san_praxedes',
    dia(8, 12): 'san_clara',
    dia(9, 5): 'san_obdulia',
    dia(9, 16): 'san_eufemia',
    dia(11, 25): 'san_catalina',
    dia(12, 4): 'san_barbara',
    dia(1, 16): 'san_marcelo_papa',
    dia(1, 26): 'san_policarpo',
    dia(1, 29): 'san_valero',
    dia(2, 1): 'san_ignacio',
    dia(2, 3): 'san_blas',
    dia(5, 25): 'san_urbano',
    dia(7, 23): 'san_apolinar',
    dia(10, 2): 'san_leodegario',
    dia(11, 15): 'san_eugenio',
    dia(10, 20): 'san_caprasio',
    dia(10, 31): 'san_quintin',
    dia(1, 23): 'san_ildefonso',
    dia(1, 25): 'san_conversion_pablo',
    dia(2, 4): 'san_gilberto',
    dia(2, 10): 'san_escolastica',
    dia(3, 4): 'san_adrian',
  };
  santos.removeWhere((f, _) => !f.isBefore(ramos) && f.isBefore(finPascua));
  return santos;
}
