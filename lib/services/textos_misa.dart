// Carga de los textos de una fiesta y sus partes. Lo usan la pantalla de la Misa y los PDF.
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:missale_mozarabicum/services/textos_incluidos.dart';
import 'package:missale_mozarabicum/models/fiesta.dart';
import 'package:missale_mozarabicum/models/texto.dart';

/// Colección de textos revisados a partir de los Word
const String coleccionTextos = 'textos_v2';

/// Partes de la misa, cada una en su recuadro (petición del usuario, 12/12/2026)
enum ParteMisa { preparacion, palabra, fieles }

/// Título latino con el que empieza la misa de los fieles, igual en todas las misas
const _inicioFieles = 'INCIPIT MISSA FIDELIUM';

/// Partes que tiene una misa: las diarias no llevan preparación
List<ParteMisa> partesDe(Fiesta fiesta) =>
    [for (final p in ParteMisa.values) if (p != ParteMisa.preparacion || !fiesta.diaria) p];

/// El título de la fiesta y los textos de una parte. Entre las tres está la misa entera.
List<Texto> textosDeParte(List<Texto> textos, ParteMisa parte) {
  final corte = textos
      .where((t) => !t.preparacion && Texto.sinMarcas(t.txt_la).trim() == _inicioFieles)
      .map((t) => t.orden)
      .firstOrNull;
  ParteMisa parteDe(Texto t) => t.preparacion
      ? ParteMisa.preparacion
      : corte != null && t.orden >= corte
          ? ParteMisa.fieles
          : ParteMisa.palabra;
  return [for (final t in textos) if (esTituloFiesta(t) || parteDe(t) == parte) t];
}

/// Textos ya leídos en esta visita: al pasar de una parte a otra no se vuelven a pedir
final _leidos = <String, (DateTime, List<Texto>)>{};
const _validez = Duration(minutes: 10);

/// Textos de la fiesta en orden, con su título al principio, en todas las ediciones e idiomas.
/// Se leen de los que van dentro de la web; si no está, de Firestore, y la copia guardada solo se
/// usa si no se puede conectar. Vacía si no hay ni conexión ni copia.
Future<List<Texto>> cargarTextosMisa(Fiesta fiesta) async {
  final leido = _leidos[fiesta.codigo];
  if (leido != null && DateTime.now().difference(leido.$1) < _validez) return leido.$2;
  final incluida = await fiestaIncluida(fiesta.codigo);
  if (incluida != null) {
    final textos = ordenarConTitulo(fiesta, incluida.textos.map(Texto.fromFirestore));
    _leidos[fiesta.codigo] = (DateTime.now(), textos);
    return textos;
  }
  final prefs = await SharedPreferences.getInstance();
  final clave = '${coleccionTextos}_${fiesta.codigo}';

  final QuerySnapshot<Map<String, dynamic>> datos;
  try {
    datos = await FirebaseFirestore.instance
        .collection(coleccionTextos)
        .where('asoc', arrayContainsAny: [fiesta.codigo, fiesta.tiempo, if (!fiesta.diaria) 'preparacion'])
        .get();
  } catch (e) {
    final copia = prefs.getString(clave);
    if (copia == null) return [];
    return [for (final t in jsonDecode(copia) as List) Texto.fromFirestore(t)];
  }

  final textos = ordenarConTitulo(fiesta, datos.docs.map((d) => Texto.fromFirestore(d.data())));
  _leidos[fiesta.codigo] = (DateTime.now(), textos);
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
// Las sapiencial e histórica, en lugar de la profecía, en el ayuno de la Epifanía
const titulosLecturas = ['PROFECÍA', 'LECTIO SAPIENTIALIS', 'LECTURA HISTÓRICA', 'PSALLENDO', 'APÓSTOL', 'EVANGELIO'];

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
