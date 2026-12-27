// El rosario, paso a paso: qué se reza y en qué cuenta. Sigue las presentaciones de la parroquia.
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';

/// Cuentas del rosario en el orden en que se rezan. La 0 es la cruz; de la 1 a la 5, las de entrada
/// (grande, tres pequeñas, grande); después, las cinco decenas, separadas por una cuenta grande.
const numeroDeCuentas = 60;

/// La medalla que une el aro con las cuentas de entrada: en ella se reza el último Gloria
const medalla = numeroDeCuentas;

bool esCuentaGrande(int i) => i == 1 || (i >= 5 && (i - 5) % 11 == 0);

/// Cuenta del Padre nuestro de un misterio (del 1 al 5)
int cuentaGrandeDe(int misterio) => 5 + 11 * (misterio - 1);

enum ClasePaso { cruz, credo, padreNuestro, jesus, gloria, lectura, magnificat, letania, oracion, bendicion }

class Paso {
  final ClasePaso clase;

  /// Encabezado: «Invocación», «Primer misterio»…
  final String parte;

  /// Lo que se reza o el nombre del misterio
  final String titulo;

  /// 0 en la invocación, del 1 al 5 en los misterios, 6 en las oraciones finales
  final int misterio;

  /// Cuenta que se tiene entre los dedos; null si no se usan las cuentas. El Gloria se reza en la cuenta
  /// grande que viene después, donde luego se reza el Padre nuestro (el último, en la medalla).
  final int? cuenta;

  /// Cuentas ya rezadas al llegar a este paso
  final int rezadas;

  /// «4 de 10» en las oraciones que se repiten
  final int? numero, de;

  final List<Linea> lineas;
  final Misterio? lectura;
  final List<(String, String)>? letania;

  const Paso({
    required this.clase,
    required this.parte,
    required this.titulo,
    required this.misterio,
    required this.rezadas,
    this.cuenta,
    this.numero,
    this.de,
    this.lineas = const [],
    this.lectura,
    this.letania,
  });
}

List<Linea> _alReves(List<Linea> lineas) =>
    [for (final l in lineas) (voz: l.voz == Voz.c ? Voz.p : Voz.c, texto: l.texto)];

List<Paso> pasosDe(SerieMisterios serie) {
  const inicio = 'Invocación';
  final pasos = <Paso>[
    const Paso(
        clase: ClasePaso.cruz,
        parte: inicio,
        titulo: 'Señal de la cruz',
        misterio: 0,
        cuenta: 0,
        rezadas: 0,
        lineas: senalDeLaCruz),
    const Paso(
        clase: ClasePaso.credo,
        parte: inicio,
        titulo: 'Credo Apostólico',
        misterio: 0,
        cuenta: 0,
        rezadas: 0,
        lineas: credo),
    const Paso(
        clase: ClasePaso.padreNuestro,
        parte: inicio,
        titulo: 'Padre nuestro',
        misterio: 0,
        cuenta: 1,
        rezadas: 1,
        lineas: padreNuestro),
    for (var n = 1; n <= 3; n++)
      Paso(
          clase: ClasePaso.jesus,
          parte: inicio,
          titulo: 'Oración de Jesús',
          misterio: 0,
          cuenta: 1 + n,
          rezadas: 1 + n,
          numero: n,
          de: 3,
          lineas: oracionDeJesusInvocacion),
    const Paso(
        clase: ClasePaso.gloria, parte: inicio, titulo: 'Gloria', misterio: 0, cuenta: 5, rezadas: 5, lineas: gloria),
  ];

  for (var m = 1; m <= 5; m++) {
    final misterio = serie.misterios[m - 1];
    final parte = '${ordinales[m - 1]} misterio';
    final grande = cuentaGrandeDe(m);
    List<Linea> turno(List<Linea> l) => m.isEven ? _alReves(l) : l;
    pasos.addAll([
      Paso(
          clase: ClasePaso.lectura,
          parte: parte,
          titulo: misterio.titulo,
          misterio: m,
          rezadas: grande,
          lectura: misterio),
      Paso(
          clase: ClasePaso.padreNuestro,
          parte: parte,
          titulo: 'Padre nuestro',
          misterio: m,
          cuenta: grande,
          rezadas: grande,
          lineas: turno(padreNuestro)),
      for (var n = 1; n <= 10; n++)
        Paso(
            clase: ClasePaso.jesus,
            parte: parte,
            titulo: 'Oración de Jesús',
            misterio: m,
            cuenta: grande + n,
            rezadas: grande + n,
            numero: n,
            de: 10,
            lineas: turno(oracionDeJesus)),
      Paso(
          clase: ClasePaso.gloria,
          parte: parte,
          titulo: 'Gloria',
          misterio: m,
          cuenta: grande + 11,
          rezadas: grande + 11,
          lineas: turno(gloria)),
    ]);
  }

  pasos.addAll([
    const Paso(
        clase: ClasePaso.magnificat,
        parte: 'Magníficat',
        titulo: 'Magníficat',
        misterio: 6,
        rezadas: numeroDeCuentas,
        lineas: magnificat),
    for (var i = 0; i < letanias.length; i++)
      Paso(
          clase: ClasePaso.letania,
          parte: 'Las letanías',
          titulo: 'Las letanías',
          misterio: 6,
          rezadas: numeroDeCuentas,
          numero: i + 1,
          de: letanias.length,
          letania: letanias[i]),
    const Paso(
        clase: ClasePaso.bendicion,
        parte: 'Bendición',
        titulo: 'Bendición',
        misterio: 6,
        rezadas: numeroDeCuentas,
        lineas: bendicion),
  ]);
  return pasos;
}

/// Lo que se reza en un paso, un párrafo cada vez, con quien lo dice
List<Linea> parrafosDe(Paso paso) => [
      for (final l in paso.lineas)
        for (final p in l.texto.split('\n\n')) (voz: l.voz, texto: p),
    ];

/// Misterios de cada día de la semana, indicados por el usuario (12/12/2026)
SerieMisterios serieDelDia(DateTime dia) => switch (dia.weekday) {
      DateTime.monday || DateTime.thursday => gozosos,
      DateTime.tuesday || DateTime.friday => dolorosos,
      _ => gloriosos,
    };
