import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';
import 'package:missale_mozarabicum/services/santos_breviario.dart';

/// Ferias de Cuaresma con horas pero sin misa (27/12/2026): los miércoles y los viernes sí la tienen
const feriasDeCuaresma = [
  ('lun', 1, 'Lunes', 'Monday', 'Feria secunda'),
  ('mar', 2, 'Martes', 'Tuesday', 'Feria tertia'),
  ('jue', 4, 'Jueves', 'Thursday', 'Feria quinta'),
  ('sab', 6, 'Sábado', 'Saturday', 'Sabbato'),
];

/// Ferias de Adviento con oficio propio en el breviario (fols. 5r-25v), sin misa (1/1/2027). El libro trae lunes,
/// miércoles y viernes en las tres primeras semanas, de lunes a viernes en la cuarta, también el sábado en la quinta y
/// solo el lunes en la sexta; de los demás días no dice nada
const feriasDeAdviento = {
  1: ['lun', 'mie', 'vie'],
  2: ['lun', 'mie', 'vie'],
  3: ['lun', 'mie', 'vie'],
  4: ['lun', 'mar', 'mie', 'jue', 'vie'],
  5: ['lun', 'mar', 'mie', 'jue', 'vie', 'sab'],
  6: ['lun'],
};
const _diasDeFeria = {
  'lun': (1, 'Lunes', 'Monday', 'Feria II'),
  'mar': (2, 'Martes', 'Tuesday', 'Feria III'),
  'mie': (3, 'Miércoles', 'Wednesday', 'Feria IV'),
  'jue': (4, 'Jueves', 'Thursday', 'Feria V'),
  'vie': (5, 'Viernes', 'Friday', 'Feria VI'),
  'sab': (6, 'Sábado', 'Saturday', 'Sabbato'),
};

/// Días de ayuno antes de Pentecostés, sin misa (27/12/2026), con los días que van después de Pascua
const ayunosDePentecostes = [
  ('mie', 45, 'Miércoles', 'Wednesday', 'Feria quarta'),
  ('jue', 46, 'Jueves', 'Thursday', 'Feria quinta'),
  ('vie', 47, 'Viernes', 'Friday', 'Feria sexta'),
];

/// Los tres días de ayuno antes de San Cipriano (fol. 256v), sin misa (31/12/2026)
const ayunosDeSanCipriano = [
  ('primer', 'First', 'Primus'),
  ('segundo', 'Second', 'Secundus'),
  ('tercer', 'Third', 'Tertius'),
];

/// Días que repiten el oficio de otro, con otro nombre (1/1/2027): código: (el que se repite, castellano, inglés, latín).
/// - Octavas de la Epifanía y de Pentecostés: los días sin fiesta son de la solemnidad (Regla, imagen 22).
/// - Tiempo pascual: el libro supone que hay oficio ferial («dies ferialis caret sono: nisi in tempore resurrectionis»),
///   pero solo trae el de la semana de Pascua; se repite, como la semana de diario.
/// - Adviento: el libro no trae martes ni jueves en las tres primeras semanas, ni de martes a viernes en la sexta: se
///   repite el día anterior que lo tiene. Estas dos últimas son deducciones.
final repeticiones = <String, (String, String, String, String)>{
  'nav4_infraoctava': ('nav4', 'Día de la octava de la Epifanía', 'Day within the octave of the Epiphany', 'Infra octavam Epiphanie'),
  'pen1_infraoctava': ('pen1', 'Día de la octava de Pentecostés', 'Day within the octave of Pentecost', 'Infra octavam Pentecosten'),
  for (final MapEntry(key: d, value: (n, es, en, la)) in _diasDeFeria.entries)
    if (n < 6) 'pascual_$d': ('pas1_$d', '$es del tiempo pascual', '$en in Eastertide', '$la tempore resurrectionis'),
  for (final (n, es, en, la) in const [(1, 'primera', 'first', 'prima'), (2, 'segunda', 'second', 'secunda'), (3, 'tercera', 'third', 'tertia')])
    for (final (d, de) in const [('mar', 'lun'), ('jue', 'mie')])
      if (_diasDeFeria[d]! case (_, final dia, final day, final feria))
        'adv${n}_$d': (
          'adv${n}_$de',
          '$dia de la $es semana de Adviento',
          '$day of the $en week of Advent',
          '$feria $la hebdomade de adventu Domini',
        ),
  for (final d in const ['mar', 'mie', 'jue', 'vie'])
    if (_diasDeFeria[d]! case (_, final dia, final day, final feria))
      'adv6_$d': ('adv6_lun', '$dia de la sexta semana de Adviento', '$day of the sixth week of Advent', '$feria sexta hebdomade de adventu Domini'),
};

/// Días que tienen horas en el breviario de 1502 pero no misa en la app (24/12/2026). Solo se usan en el
/// calendario de la Liturgia de las Horas: el de las misas, el de las lecturas y la próxima celebración
/// siguen saliendo de `celebracionesCercaDe`.
final Map<String, Fiesta> fichasSoloHoras = {
  for (final f in [
    Fiesta(
      codigo: 'difuntos',
      nombre_es: 'Conmemoración de todos los fieles difuntos',
      nombre_en: 'Commemoration of all the faithful departed',
      nombre_la: 'Commemoratio omnium fidelium defunctorum',
      tiempo: 'dpe',
    ),
    Fiesta(
      codigo: 'san_tomas_canterbury',
      nombre_es: 'Santo Tomás de Canterbury, arzobispo y mártir',
      nombre_en: 'Saint Thomas of Canterbury, archbishop and martyr',
      nombre_la: 'Sancti Thome archiepiscopi et martyris',
      tiempo: 'nav',
    ),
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
    Fiesta(
      codigo: 'octava_corpus',
      nombre_es: 'Día de la octava del Corpus Christi',
      nombre_en: 'Day within the octave of Corpus Christi',
      nombre_la: 'Infra octavam corporis Christi',
      tiempo: 'dpe',
    ),
    Fiesta(
      codigo: 'dpe_adviento_juan',
      nombre_es: 'Domingo por el adviento de San Juan Bautista',
      nombre_en: 'Sunday for the advent of Saint John the Baptist',
      nombre_la: 'In dominico pro adventu sancti Johannis Baptiste',
      tiempo: 'dpe',
    ),
    for (final (_, _, codigo, es, en, la) in santosSoloHoras)
      Fiesta(codigo: codigo, nombre_es: es, nombre_en: en, nombre_la: la, tiempo: 'san'),
    for (final (n, es, en, la) in const [
      (2, 'Lunes', 'Monday', 'Feria II'),
      (3, 'Martes', 'Tuesday', 'Feria III'),
      (4, 'Miércoles', 'Wednesday', 'Feria IV'),
      (5, 'Jueves', 'Thursday', 'Feria V'),
      (6, 'Viernes', 'Friday', 'Feria VI'),
    ])
      Fiesta(codigo: 'feria$n', nombre_es: es, nombre_en: en, nombre_la: la, tiempo: 'dep'),
    Fiesta(
      codigo: 'sabado_santa_maria',
      nombre_es: 'Santa María en sábado',
      nombre_en: 'Saint Mary on Saturday',
      nombre_la: 'Sabbato sancte Marie',
      tiempo: 'dep',
    ),
    for (final (n, es, en, la) in const [
      (1, 'primera', 'first', 'primum'),
      (2, 'segunda', 'second', 'secundum'),
      (3, 'tercera', 'third', 'tertium'),
      (4, 'cuarta', 'fourth', 'quartum'),
      (5, 'quinta', 'fifth', 'quintum'),
    ])
      for (final (sufijo, _, dia, day, feria) in feriasDeCuaresma)
        Fiesta(
          codigo: 'cua${n}_$sufijo',
          nombre_es: '$dia de la $es semana de Cuaresma',
          nombre_en: '$day of the $en week of Lent',
          nombre_la: '$feria post $la dominicum quadragesime',
          tiempo: 'cua',
        ),
    for (final (n, es, en, la) in const [
      (1, 'primera', 'first', 'prime'),
      (2, 'segunda', 'second', 'secunde'),
      (3, 'tercera', 'third', 'tertie'),
      (4, 'cuarta', 'fourth', 'quarte'),
      (5, 'quinta', 'fifth', 'quinte'),
      (6, 'sexta', 'sixth', 'sexte'),
    ])
      for (final d in feriasDeAdviento[n]!)
        if (_diasDeFeria[d]! case (_, final dia, final day, final feria))
          Fiesta(
            codigo: 'adv${n}_$d',
            nombre_es: '$dia de la $es semana de Adviento',
            nombre_en: '$day of the $en week of Advent',
            nombre_la: '$feria $la hebdomade de adventu Domini',
            tiempo: 'adv',
          ),
    Fiesta(
      codigo: 'nav_vigilia',
      nombre_es: 'Vigilia de Navidad',
      nombre_en: 'Vigil of Christmas',
      nombre_la: 'In vigilia Nativitatis Domini',
      tiempo: 'adv',
    ),
    // Los dos primeros días de la Semana Santa no tienen misa; el miércoles, sí
    for (final (sufijo, _, dia, day, feria) in feriasDeCuaresma.take(2))
      Fiesta(
        codigo: 'cua6_$sufijo',
        nombre_es: '$dia Santo',
        nombre_en: 'Holy $day',
        nombre_la: '$feria post Ramos palmarum',
        tiempo: 'cua',
      ),
    for (final (sufijo, _, dia, day, feria) in ayunosDePentecostes)
      Fiesta(
        codigo: 'pen_ay_$sufijo',
        nombre_es: '$dia de ayuno antes de Pentecostés',
        nombre_en: '$day of the fast before Pentecost',
        nombre_la: '$feria ante sanctum Pentecosten',
        tiempo: 'pen',
      ),
    for (final (codigo, santoEs, santoEn, santoLa) in const [
      ('ayuno_cip', 'San Cipriano', 'Saint Cyprian', 'sancti Cipriani'),
      ('ayuno_nov', 'San Martín', 'Saint Martin', 'sancti Martini'),
    ])
      for (final (i, (es, en, la)) in ayunosDeSanCipriano.indexed)
        Fiesta(
          codigo: '$codigo${i + 1}',
          nombre_es: '${es[0].toUpperCase()}${es.substring(1)} día del ayuno de $santoEs',
          nombre_en: '$en day of the fast of $santoEn',
          nombre_la: '$la dies jejunii $santoLa',
          tiempo: 'dpe',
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
    // «Commemoratio omnium fidelium defunctorum», 2 de noviembre en el calendario impreso (imagen 19). El libro no dice
    // qué se hace si es domingo: pasa al lunes, como en el uso común
    DateTime(y, 11, DateTime(y, 11, 2).weekday == DateTime.sunday ? 3 : 2): 'difuntos',
  };
}

/// Santos con misa en la app que no están en el breviario: su día es de diario en las horas (1/1/2027)
const _sinOficio = {'san_marcelo', 'san_clementino_teodoro'};

/// Días que el calendario impreso del breviario (imágenes 9-20) deja sin santo, por meses. Solo en ellos se
/// reza el oficio de diario o, los sábados, el de Santa María: los demás tienen su santo, aunque aún no tenga
/// horas en la app. Las vigilias (23 de febrero y de junio, 9 de agosto, 20 de septiembre) tampoco tienen oficio en el
/// libro: son de diario (1/1/2027). Fuera quedan el 27 de junio (santo añadido a mano) y los días de ayuno antes de San
/// Cipriano y de San Martín.
const _diasLibres = <int, Set<int>>{
  2: {8, 11, 15, 18, 19, 21, 23, 24, 25, 26, 27},
  3: {4, 5, 6, 9, 11, 23, 24, 26, 27, 29, 31},
  4: {1, 2, 5, 6, 7, 8, 11, 15, 16, 17, 18, 19, 20},
  5: {13, 15, 16, 17, 18, 20, 22, 23, 27, 29, 30},
  6: {3, 4, 5, 6, 7, 10, 21, 23},
  7: {3, 4, 5, 8, 14, 19},
  8: {9, 16, 21, 31},
  9: {3, 4, 6, 7, 19, 20, 24, 25},
  10: {3, 5, 10, 11, 12, 16, 19, 26},
  11: {3, 4, 5, 7, 14},
};

/// Oficio de diario (fols. 54v-61v) y de Santa María en sábado (61v-63r), en el tiempo corriente: entre el
/// primer domingo después de la octava de la Epifanía y el primero de Cuaresma, y desde el lunes siguiente a la octava de
/// Pentecostés hasta el Adviento. El libro solo trae una semana, que se repite. Los tres días que siguen a la Ceniza
/// no tienen oficio propio, y el aleluya no se cierra hasta el primer domingo (fol. 82r): son de diario (26/12/2026).
Map<DateTime, String> _diasDeDiario(int y) {
  final pascua = pascuaDe(y), cuaresma = masDias(pascua, -42), trasPentecostes = masDias(pascua, 57);
  final bisiesto = DateTime(y, 2, 29).month == 2;
  var adviento = DateTime(y, 12, 24);
  while (adviento.weekday != DateTime.sunday) {
    adviento = masDias(adviento, -1);
  }
  adviento = masDias(adviento, -35);
  return {
    for (final MapEntry(key: mes, value: dias) in _diasLibres.entries)
      for (final n in dias)
        // En los bisiestos, San Matías pasa al 25 de febrero y con él se corren un día los siguientes
        if (DateTime(y, mes, mes == 2 && n > 24 && bisiesto ? n + 1 : n) case final d when d.weekday != DateTime.sunday)
          if (d.isBefore(cuaresma) || (!d.isBefore(trasPentecostes) && d.isBefore(adviento)))
            d: d.weekday == DateTime.saturday ? 'sabado_santa_maria' : 'feria${d.weekday + 1}'
          else if (d.isAfter(masDias(pascua, 7)) && d.isBefore(masDias(pascua, 45)))
            d: d.weekday == DateTime.saturday ? 'sabado_santa_maria' : 'pascual_${_diasDeFeria.keys.elementAt(d.weekday - 1)}'
          else if (d.isAfter(masDias(pascua, 49)) && d.isBefore(masDias(pascua, 56)))
            d: 'pen1_infraoctava',
    for (final n in const [10, 12])
      if (DateTime(y, 1, n).weekday != DateTime.sunday) DateTime(y, 1, n): 'nav4_infraoctava',
  };
}

/// Los días de Adviento entre semana (1/1/2027) y, el 24 de diciembre, la vigilia de Navidad. Los sábados que el
/// calendario impreso deja sin santo son de Santa María («omnibus sabbatis per totum annum», fol. 61v), menos el de la
/// quinta semana, que tiene oficio propio. Ceden ante el santo del día
Map<DateTime, String> _diasDeAdviento(int y) {
  var sexto = DateTime(y, 12, 24);
  while (sexto.weekday != DateTime.sunday) {
    sexto = masDias(sexto, -1);
  }
  return {
    for (final (mes, d) in const [(11, 26), (11, 28), (12, 3), (12, 5), (12, 17), (12, 19), (12, 23)])
      if (DateTime(y, mes, d).weekday == DateTime.saturday) DateTime(y, mes, d): 'sabado_santa_maria',
    for (final MapEntry(key: n, value: dias) in feriasDeAdviento.entries)
      for (final d in dias) masDias(sexto, 7 * (n - 6) + _diasDeFeria[d]!.$1): 'adv${n}_$d',
    for (final MapEntry(key: n, value: dias) in const {
      1: ['mar', 'jue'],
      2: ['mar', 'jue'],
      3: ['mar', 'jue'],
      6: ['mar', 'mie', 'jue', 'vie'],
    }.entries)
      for (final d in dias)
        if (masDias(sexto, 7 * (n - 6) + _diasDeFeria[d]!.$1) case final x when x.month < 12 || x.day < 24) x: 'adv${n}_$d',
    if (DateTime(y, 12, 24).weekday != DateTime.sunday) DateTime(y, 12, 24): 'nav_vigilia',
  };
}

/// Los santos del calendario del breviario sin misa en la app, y los que en él tienen otro día que en el misal. Si
/// caen en un domingo principal pasan al lunes, como los demás; ceden ante la Ceniza, las ferias de Cuaresma con
/// misa, la Semana Santa, la de Pascua y el Corpus, y, si van trasladados, ante el santo de ese día
Map<DateTime, String> _santosDelBreviario(int y, Map<DateTime, String> misas) {
  final bisiesto = DateTime(y, 2, 29).month == 2;
  final dias = <DateTime, String>{}, trasladados = <DateTime, String>{};
  for (final (mes, n, codigo) in [
    for (final (mes, n, codigo, _, _, _) in santosSoloHoras) (mes, n, codigo),
    ...otroDiaEnElBreviario,
  ]) {
    final suDia = DateTime(y, mes, mes == 2 && n > 24 && bisiesto ? n + 1 : n);
    final dia = diaDeLaFiesta(suDia);
    final misa = misas[dia] ?? '';
    // El domingo de la octava de la Epifanía cede ante el santo del libro
    if (misa != 'nav4_octava' && RegExp('^(adv|nav|cua|pas|pen|dpe_cc)').hasMatch(misa)) continue;
    if (dia != suDia && misa.startsWith('san_')) continue;
    // «Et si forte sequenti die aliud festum magis solenne evenerit: de eo dicatur» (Regla, imagen 22): el trasladado
    // cede ante el santo de ese día, salvo que este sea de nueve lecciones y el trasladado no (1/1/2027)
    final trasladado = trasladados[dia];
    if (dia == suDia && trasladado != null && nueveLecciones.contains(codigo) && !nueveLecciones.contains(trasladado)) {
      continue;
    }
    if (dia != suDia) trasladados[dia] = codigo;
    dias[dia] = codigo;
  }
  return dias;
}

/// Días en que el calendario del breviario de 1502 (imágenes 9-20) no coincide con el de las misas: en las
/// horas mandan las fechas del libro (24/12/2026). El 29 de diciembre es Santo Tomás de Canterbury y el 30,
/// la traslación de Santiago, que en el misal tiene la misa el 29; San Pablo ermitaño, el 9 de enero (su misa, el 15)
Map<DateTime, String> _fechasDelLibro(int y) => {
      DateTime(y, 1, 9): 'san_pablo_ermitano',
      DateTime(y, 12, 29): 'san_tomas_canterbury',
      DateTime(y, 12, 30): 'nav_santiago',
    };

/// Lunes, martes, jueves y sábados de las cinco semanas de Cuaresma. Si ese día hay un santo con horas, se reza
/// el santo, como en las misas; los miércoles y los viernes, no
Map<DateTime, String> _feriasDeCuaresma(int y) => {
      for (var n = 1; n <= 5; n++)
        for (final (sufijo, dias, _, _, _) in feriasDeCuaresma)
          masDias(pascuaDe(y), -7 * (7 - n) + dias): 'cua${n}_$sufijo',
    };

/// Lunes y Martes Santo, y los ayunos del miércoles, el jueves y el viernes antes de Pentecostés (238r; el del
/// sábado es la vigilia, que tiene misa): ningún santo les quita el sitio
Map<DateTime, String> _semanaSantaYAyunos(int y) => {
      for (final (sufijo, dias, _, _, _) in feriasDeCuaresma.take(2))
        masDias(pascuaDe(y), -7 + dias): 'cua6_$sufijo',
      for (final (sufijo, dias, _, _, _) in ayunosDePentecostes) masDias(pascuaDe(y), dias): 'pen_ay_$sufijo',
    };

/// Los ayunos de «tribus diebus ante festum» de San Cipriano, que en el calendario del libro es el 14 de septiembre
/// (del 11 al 13), y de San Martín, el 11 de noviembre (del 8 al 10). El domingo no se ayuna, como en el de la Epifanía.
/// Van por delante de los santos, como los demás ayunos
Map<DateTime, String> _ayunosDeOtono(int y) {
  final dias = <DateTime, String>{};
  for (final (mes, ultimo, codigo) in const [(9, 13, 'ayuno_cip'), (11, 10, 'ayuno_nov')]) {
    for (var d = DateTime(y, mes, ultimo), n = 3; n > 0; d = masDias(d, -1)) {
      if (d.weekday != DateTime.sunday) dias[d] = '$codigo${n--}';
    }
  }
  return dias;
}

/// La octava del Corpus: «per octavam corporis Christi omnia dicantur ut in die» (fol. 253v). Los santos de esos días
/// solo se conmemoran, «ad plenum de corpore Christi» (251v), menos San Juan Bautista y San Pedro y San Pablo, que
/// tienen octava propia en la Regla; el domingo tiene su oficio (31/12/2026)
Map<DateTime, String> _octavaDelCorpus(int y) => {
      for (var n = 61; n <= 67; n++)
        if (masDias(pascuaDe(y), n) case final d
            when d.weekday != DateTime.sunday && !(d.month == 6 && (d.day == 24 || d.day == 29)))
          d: 'octava_corpus',
    };

/// «In dominico pro adventu sancti Johannis Baptiste» (fol. 371v): el domingo anterior al 24 de junio, si es un domingo
/// corriente sin santo (1/1/2027)
DateTime _domingoAntesDeSanJuan(int y) {
  final d = DateTime(y, 6, 23);
  return masDias(d, -(d.weekday % 7));
}

/// Los días del breviario cerca de un año. Si un día tiene misa y horas, manda su celebración, salvo en las
/// fechas del libro
Map<DateTime, String> diasDelBreviario(int year, Set<String> conHoras) {
  conHoras = {
    ...conHoras,
    for (final MapEntry(:key, :value) in repeticiones.entries)
      if (conHoras.contains(value.$1)) key,
    for (var n = 2; n <= 7; n++)
      if (conHoras.contains('dpe$n')) 'dpe${n}_rep',
  };
  final delLibro = {for (var y = year - 1; y <= year + 1; y++) ..._fechasDelLibro(y)};
  final cambiados = {...delLibro.values, for (final (_, _, codigo) in otroDiaEnElBreviario) codigo};
  final misas = celebracionesCercaDe(year);
  return {
    // El domingo de la octava de la Epifanía, las horas de la fiesta, si el libro no pone otra cosa ese día
    for (final e in misas.entries)
      if (e.value == 'nav4_octava' && conHoras.contains('nav4')) e.key: e.value,
    // Si ese día hay una misa, no es de diario, aunque la misa no tenga todavía horas
    for (var y = year - 1; y <= year + 1; y++)
      for (final e in _diasDeDiario(y).entries)
        if (conHoras.contains(e.value) && (!misas.containsKey(e.key) || _sinOficio.contains(misas[e.key]) || cambiados.contains(misas[e.key]))) e.key: e.value,
    // Un domingo cuyo santo no está en el breviario: el oficio del domingo (1/1/2027)
    for (var y = year - 1; y <= year + 1; y++)
      for (final e in domingosRepetidos(y).entries)
        if (conHoras.contains(e.value) && _sinOficio.contains(misas[e.key])) e.key: e.value,
    for (var y = year - 1; y <= year + 1; y++)
      for (final e in _feriasDeCuaresma(y).entries)
        if (conHoras.contains(e.value)) e.key: e.value,
    // Si ese día hay misa de un santo, no es de feria, aunque el santo no tenga todavía horas
    for (var y = year - 1; y <= year + 1; y++)
      for (final e in _diasDeAdviento(y).entries)
        if (conHoras.contains(e.value) && (!misas.containsKey(e.key) || _sinOficio.contains(misas[e.key]))) e.key: e.value,
    for (var y = year - 1; y <= year + 1; y++)
      for (final e in _santosDelBreviario(y, misas).entries)
        if (conHoras.contains(e.value)) e.key: e.value,
    for (var y = year - 1; y <= year + 1; y++)
      for (final e in _diasSoloHoras(y).entries)
        if (conHoras.contains(e.value)) e.key: e.value,
    for (final e in misas.entries)
      if (conHoras.contains(e.value) && !cambiados.contains(e.value)) e.key: e.value,
    for (var y = year - 1; y <= year + 1; y++)
      if (_domingoAntesDeSanJuan(y) case final d
          when conHoras.contains('dpe_adviento_juan') &&
              RegExp(r'^dpe([2-9]|\d\d)$').hasMatch(misas[d] ?? '') &&
              !_santosDelBreviario(y, misas).containsKey(d))
        d: 'dpe_adviento_juan',
    for (final e in delLibro.entries)
      if (conHoras.contains(e.value)) e.key: e.value,
    for (var y = year - 1; y <= year + 1; y++)
      for (final e in {..._semanaSantaYAyunos(y), ..._octavaDelCorpus(y), ..._ayunosDeOtono(y)}.entries)
        if (conHoras.contains(e.value)) e.key: e.value,
  };
}

/// Código del día en el breviario; null si no tiene horas
String? codigoDelBreviario(DateTime d, Set<String> conHoras) =>
    diasDelBreviario(d.year, conHoras)[DateTime(d.year, d.month, d.day)];

/// Ficha de un día del breviario
Future<Fiesta?> fichaDelBreviario(String codigo) async {
  if (repeticiones[codigo] case (final de, final es, final en, final la)) {
    final f = await fichaDelBreviario(de);
    return f == null
        ? null
        : Fiesta(codigo: f.codigo, nombre_es: es, nombre_en: en, nombre_la: la, tiempo: f.tiempo, diaria: f.diaria);
  }
  return fichasSoloHoras[codigo] ?? await getFiesta(codigo);
}

/// Color de un día del breviario
Color colorDelBreviario(DateTime d, Set<String> conHoras) => colorDeOficio(codigoDelBreviario(d, conHoras) ?? '');

/// Color de un oficio: los días de diario, en verde, como los domingos corrientes; Santa María, en blanco
Color colorDeOficio(String codigo) {
  if (repeticiones[codigo] case (final de, _, _, _)) return colorDeOficio(de);
  // La octava, con el color de su fiesta; Santo Tomás, en rojo, como los demás mártires
  if (codigo.startsWith('feria')) return colorOrdinario;
  if (codigo == 'sabado_santa_maria') return colorBlanco;
  if (codigo == 'difuntos') return colorNegro;
  if (santosSoloHoras.any((s) => s.$3 == codigo)) {
    return martiresSoloHoras.contains(codigo) ? colorMartires : colorBlanco;
  }
  return colorDeCodigo(switch (codigo) {
    'octava_epifania' => 'nav4',
    'octava_corpus' => 'dpe_cc',
    'nav_vigilia' => 'adv6',
    'ayuno_cip1' || 'ayuno_cip2' || 'ayuno_cip3' || 'ayuno_nov1' || 'ayuno_nov2' || 'ayuno_nov3' => 'nav_ayuno',
    'san_tomas_canterbury' => 'san_policarpo',
    _ => codigo,
  });
}
