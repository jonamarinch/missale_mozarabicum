// Carga de los textos de una fiesta y sus partes. Lo usan la pantalla de la Misa y los PDF.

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

/// Celebraciones sin misa de los fieles: el Viernes Santo (misal, págs. 167-174), en una sola parte
const _sinMisaDeLosFieles = {'cua_viernes_santo'};

/// Partes que tiene una misa: las diarias no llevan preparación
List<ParteMisa> partesDe(Fiesta fiesta) => _sinMisaDeLosFieles.contains(fiesta.codigo)
    ? [ParteMisa.palabra]
    : [
        for (final p in ParteMisa.values)
          if (p != ParteMisa.preparacion || !fiesta.diaria) p
      ];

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
  return [
    for (final t in textos)
      if (esTituloFiesta(t) || parteDe(t) == parte) t
  ];
}

/// Textos ya leídos en esta visita: al pasar de una parte a otra no se vuelven a pedir
final _leidos = <String, (DateTime, List<Texto>)>{};
const _validez = Duration(minutes: 10);

/// Textos de la fiesta en orden, con su título al principio, en todas las ediciones e idiomas.
///
/// Se leen de Firestore, pero cada navegador guarda una copia de las misas que abre y solo la vuelve a
/// descargar cuando cambia (19/12/2026): así un cambio en Firestore se ve sin publicar las webs y no se
/// agota el límite de 50.000 lecturas al día (cada misa son más de 500). Para saber si ha cambiado, se lee
/// solo la ficha de la fiesta, que lleva `version_textos` y `num_textos` (los pone fase5_subir.js).
/// Sin conexión o sin lecturas, la copia guardada; si no la hay, los textos que van dentro de la web.
/// Vacía si no hay nada de eso.
Future<List<Texto>> cargarTextosMisa(Fiesta fiesta) async {
  // Con el nombre: el domingo de la octava lleva los textos de la Epifanía con otro título
  final clave = '${fiesta.codigo}/${fiesta.nombre_es}';
  final leido = _leidos[clave];
  if (leido != null && DateTime.now().difference(leido.$1) < _validez) return leido.$2;
  List<Map<String, dynamic>>? datos;
  try {
    datos = await _deFirestore(fiesta);
  } catch (_) {
    datos = null;
  }
  if (datos == null) {
    final incluida = await fiestaIncluida(fiesta.codigo);
    datos = incluida?.textos;
  }
  if (datos == null) return [];
  final textos = ordenarConTitulo(fiesta, datos.map(Texto.fromFirestore));
  _leidos[clave] = (DateTime.now(), textos);
  return textos;
}

/// Los datos de los textos de la fiesta en Firestore o en su copia del navegador; null si no hay ninguno
Future<List<Map<String, dynamic>>?> _deFirestore(Fiesta fiesta) async {
  final db = FirebaseFirestore.instance;
  final consulta = db
      .collection(coleccionTextos)
      .where('asoc', arrayContainsAny: [fiesta.codigo, fiesta.tiempo, if (!fiesta.diaria) 'preparacion']);
  final prefs = await SharedPreferences.getInstance();
  final clave = 'version_textos_${fiesta.codigo}';
  // Copia que guardaba la versión anterior de la app; ya no se usa
  await prefs.remove('${coleccionTextos}_${fiesta.codigo}');

  final String? version;
  final int? numero;
  try {
    final ficha =
        (await db.collection('fiestas').doc(fiesta.codigo).get(const GetOptions(source: Source.server))).data();
    version = ficha?['version_textos'] as String?;
    numero = (ficha?['num_textos'] as num?)?.toInt();
  } catch (_) {
    return _copiaGuardada(consulta, null);
  }
  if (version != null && prefs.getString(clave) == version) {
    final copia = await _copiaGuardada(consulta, numero);
    if (copia != null) return copia;
  }
  try {
    final docs = (await consulta.get(const GetOptions(source: Source.server))).docs;
    if (version != null && (numero == null || docs.length == numero)) await prefs.setString(clave, version);
    return [for (final d in docs) d.data()];
  } catch (_) {
    return _copiaGuardada(consulta, null);
  }
}

/// Los textos guardados en el navegador; null si no están todos (los que se esperan, si se sabe cuántos)
Future<List<Map<String, dynamic>>?> _copiaGuardada(Query<Map<String, dynamic>> consulta, int? numero) async {
  try {
    final docs = (await consulta.get(const GetOptions(source: Source.cache))).docs;
    if (docs.isEmpty || (numero != null && docs.length != numero)) return null;
    return [for (final d in docs) d.data()];
  } catch (_) {
    return null;
  }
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
// Las sapiencial e histórica, en lugar de la profecía, en el ayuno de la Epifanía; en Cuaresma, la segunda lectura
// del Antiguo Testamento (LECTIO) y el tracto, que van con la profecía (las preces no son lectura)
const titulosLecturas = [
  'PROFECÍA',
  'LECTIO PROPHETICA',
  'LECTIO SAPIENTIALIS',
  'LECTURA HISTÓRICA',
  'LECTIO HISTORICA',
  'LECTIO',
  'TRACTUS',
  'PSALLENDO',
  'APÓSTOL',
  'EVANGELIO'
];

/// El título de la fiesta y, de cada lectura, desde su título hasta el final de su sección
List<Texto> soloLecturas(List<Texto> textos) {
  final inicio = <int, double>{};
  for (final t in textos) {
    if (t.tipo == 5 && t.seccion != null && titulosLecturas.contains(Texto.sinMarcas(t.txt_la).trim())) {
      inicio.putIfAbsent(t.seccion!, () => t.orden); // el primer título de la sección
    }
  }
  return [
    for (final t in textos)
      if (esTituloFiesta(t) || (inicio[t.seccion] != null && t.orden >= inicio[t.seccion]!)) t,
  ];
}

/// Los textos propios de la fiesta o de su tiempo (violeta en el Word)
List<Texto> soloPropios(List<Texto> textos) => [
      for (final t in textos)
        if (!t.ordinario) t
    ];

/// El título de la fiesta lo añade la app: no tiene edición
bool esTituloFiesta(Texto t) => t.tipo == 8 && t.ediciones.isEmpty;
