// Las horas del Breviario de 1502 (20/12/2026): van dentro de la app, en assets/horas/, con los mismos campos
// que los textos de la misa (las genera src/horas.py del importador). No se leen de Firestore.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:missale_mozarabicum/models/texto.dart';
import 'package:missale_mozarabicum/services/dias_breviario.dart';

/// Las horas en el orden del breviario: el día empieza en las vísperas de la víspera («visperas», la tarde
/// anterior) y acaba en las del mismo día («visperas2», que el breviario llama «Exeunte vespera»)
/// y, en las ferias de Cuaresma, en las completas de esa noche («completas2»). Santa Rufina tiene oficio propio el
/// mismo día que Santa Justa (fols. 381v-382v)
const horasDelBreviario = ['visperas', 'completas', 'maitines', 'aurora', 'prima', 'tercia', 'sexta', 'nona', 'visperas_rufina', 'maitines_rufina', 'visperas2', 'completas2'];

/// Un día de diario: los del tiempo corriente, los de Adviento, los de Cuaresma y los ayunos de antes de Pentecostés
bool esDeDiario(String codigo) =>
    codigo.startsWith('feria') || codigo.startsWith('ayuno_cip') || codigo.startsWith('ayuno_nov') || RegExp(r'^(adv\d|cua\d|pen_ay)_(lun|mar|mie|jue|vie|sab)$').hasMatch(codigo);

/// Los días de diario solo tienen unas vísperas, las de su tarde: se llaman «Vísperas», sin más
String nombreHora(String hora, String idioma, {String codigo = ''}) => switch ((idioma, hora)) {
      ('la', 'visperas2') when esDeDiario(codigo) => 'Ad Vesperos',
      ('en', 'visperas2') when esDeDiario(codigo) => 'Vespers',
      (_, 'visperas2') when esDeDiario(codigo) => 'Vísperas',
      ('la', 'visperas') => 'Ad Vesperos',
      ('la', 'completas' || 'completas2') => 'Ad Completas',
      ('la', 'maitines') => 'Ad Matutinum',
      ('la', 'aurora') => 'Ad Auroram',
      ('la', 'prima') => 'Ad Primam',
      ('la', 'tercia') => 'Ad Tertiam',
      ('la', 'sexta') => 'Ad Sextam',
      ('la', 'nona') => 'Ad Nonam',
      ('la', 'visperas_rufina') => 'Ad Vesperos sancte Rufine',
      ('la', 'maitines_rufina') => 'Ad Matutinum sancte Rufine',
      ('la', 'visperas2') => 'Exeunte vespera',
      ('en', 'visperas') => 'First Vespers',
      ('en', 'completas' || 'completas2') => 'Compline',
      ('en', 'maitines') => 'Matins',
      ('en', 'aurora') => 'Dawn',
      ('en', 'prima') => 'Prime',
      ('en', 'tercia') => 'Terce',
      ('en', 'sexta') => 'Sext',
      ('en', 'nona') => 'None',
      ('en', 'visperas_rufina') => 'Vespers of Saint Rufina',
      ('en', 'maitines_rufina') => 'Matins of Saint Rufina',
      ('en', 'visperas2') => 'Second Vespers',
      (_, 'visperas') => 'Primeras vísperas',
      (_, 'completas' || 'completas2') => 'Completas',
      (_, 'maitines') => 'Maitines',
      (_, 'aurora') => 'Aurora',
      (_, 'prima') => 'Prima',
      (_, 'tercia') => 'Tercia',
      (_, 'sexta') => 'Sexta',
      (_, 'nona') => 'Nona',
      (_, 'visperas_rufina') => 'Vísperas de santa Rufina',
      (_, 'maitines_rufina') => 'Maitines de santa Rufina',
      (_, 'visperas2') => 'Segundas vísperas',
      _ => hora,
    };

String tituloHoras(String idioma) => switch (idioma) {
      'en' => 'Liturgy of the Hours',
      'la' => 'Officium divinum',
      _ => 'Liturgia de las Horas',
    };

Map<String, List<String>>? _indice;

/// Índice de las horas: código de la fiesta → sus horas, en orden
Future<Map<String, List<String>>> indiceDeHoras() async {
  if (_indice == null) {
    try {
      final datos = jsonDecode(await rootBundle.loadString('assets/horas/indice.json')) as Map<String, dynamic>;
      _indice = {for (final e in datos.entries) e.key: List<String>.from(e.value as List)};
    } catch (_) {
      _indice = {};
    }
  }
  return _indice!;
}

/// Horas que tiene un día, en su orden; vacía si no tiene ninguna
Future<List<String>> horasDe(String codigo) async => (await indiceDeHoras())[codigo] ?? const [];

/// Primer día con horas igual o posterior a uno dado; null si no hay ninguno
DateTime? proximoDiaConHoras(DateTime desde, Set<String> conHoras) {
  final hoy = DateTime(desde.year, desde.month, desde.day);
  final dias = [
    for (final d in diasDelBreviario(hoy.year, conHoras).keys)
      if (!d.isBefore(hoy)) d
  ]..sort();
  return dias.firstOrNull;
}

/// Los textos de una hora de un día, en orden
Future<List<Texto>> textosDeHora(String codigo, String hora) async {
  final datos = jsonDecode(await rootBundle.loadString('assets/horas/${codigo}_$hora.json')) as List;
  return [for (final d in datos) Texto.fromFirestore(Map<String, dynamic>.from(d as Map))];
}
