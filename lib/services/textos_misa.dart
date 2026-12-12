// Carga de los textos de una fiesta y sus partes. Lo usan la pantalla de la Misa y los PDF.
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/models/texto.dart';

/// Colección de textos revisados a partir de los Word
const String coleccionTextos = 'textos_v2';

/// Textos de la fiesta en orden, con su título al principio, en todas las ediciones e idiomas.
/// Se leen de Firestore para que las correcciones se vean enseguida; la copia guardada solo se
/// usa si no se puede conectar. Vacía si no hay ni conexión ni copia.
Future<List<Texto>> cargarTextosMisa(Fiesta fiesta) async {
  final prefs = await SharedPreferences.getInstance();
  final clave = '${coleccionTextos}_${fiesta.codigo}';

  final QuerySnapshot<Map<String, dynamic>> datos;
  try {
    datos = await FirebaseFirestore.instance
        .collection(coleccionTextos)
        .where('asoc', arrayContainsAny: [fiesta.codigo, fiesta.tiempo])
        .get();
  } catch (e) {
    final copia = prefs.getString(clave);
    if (copia == null) return [];
    return [for (final t in jsonDecode(copia) as List) Texto.fromFirestore(t)];
  }

  final textos = ordenarConTitulo(fiesta, datos.docs.map((d) => Texto.fromFirestore(d.data())));
  await prefs.setString(clave, jsonEncode(textos.map((t) => t.toJson()).toList()));
  return textos;
}

/// Se ordena aquí: así la colección no necesita un índice compuesto en Firestore
List<Texto> ordenarConTitulo(Fiesta fiesta, Iterable<Texto> textos) => [
      Texto.titulo(
        fiesta.nombre_es.toUpperCase(),
        fiesta.nombre_en.toUpperCase(),
        fiesta.nombre_la.toUpperCase(),
        fiesta.codigo,
      ),
      ...textos.toList()..sort((a, b) => a.orden.compareTo(b.orden)),
    ];

/// Títulos latinos de las cuatro lecturas: Profecía, Salmo, Apóstol y Evangelio. Las Laudes
/// («LAUDA») no se incluyen; para añadirlas basta con ponerlas aquí.
const titulosLecturas = ['PROFECÍA', 'PSALLENDO', 'APÓSTOL', 'EVANGELIO'];

/// El título de la fiesta y, de cada lectura, desde su título hasta el final de su sección
List<Texto> soloLecturas(List<Texto> textos) {
  final inicio = <int, double>{
    for (final t in textos)
      if (t.tipo == 5 && t.seccion != null && titulosLecturas.contains(Texto.sinMarcas(t.txt_la).trim()))
        t.seccion!: t.orden,
  };
  return [
    for (final t in textos)
      if (esTituloFiesta(t) || (inicio[t.seccion] != null && t.orden >= inicio[t.seccion]!)) t,
  ];
}

/// Los textos propios de la fiesta o de su tiempo (violeta en el Word)
List<Texto> soloPropios(List<Texto> textos) => [for (final t in textos) if (!t.ordinario) t];

/// El título de la fiesta lo añade la app: no tiene edición
bool esTituloFiesta(Texto t) => t.tipo == 8 && t.ediciones.isEmpty;
