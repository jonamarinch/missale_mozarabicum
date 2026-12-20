import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:missale_mozarabicum/services/textos_incluidos.dart';

/// Fiestas cargadas y revisadas en Firestore. Las demás de Adviento se pueden abrir desde el
/// calendario, pero la Misa avisa de que aún solo tiene los textos comunes.
const List<String> fiestasCargadas = [
  'adv1',
  'adv2',
  'adv3',
  'adv4',
  'adv5',
  'adv6',
  'nav1',
  'nav_esteban',
  'nav_juan',
  'nav_inocentes',
  'san_clemente',
  'san_anunciacion',
  'nav2',
  'nav3',
  'nav_ayuno',
  'nav4',
  'dep1',
  'dep2',
  'dep3',
  'dep4',
  'dep5',
  'dep6',
  'dep7',
  'dep8',
  'dep9',
  'cua1',
  'cua2',
  'cua3',
  'cua4',
  'cua5',
  'pas1',
  'pas2',
  'pas3',
  'pas4',
  'pas5',
  'pas6',
  'pas7',
  'pas8',
  'pen1',
  'dpe1',
  'dpe2',
  'dpe3',
  'dpe4',
  'dpe5',
  'dpe6',
  'dpe7',
  'dpe_cc',
  'san_saturnino',
  'san_andres',
  'san_eulalia',
  'san_tomas',
  'nav_santiago',
  'san_juan_bautista',
  'san_pedro_pablo',
  'san_asuncion',
  'san_todos_santos',
  'san_purificacion',
  'san_catedra_pedro',
  'san_cruz_mayo',
  'san_lorenzo',
  'san_natividad_virgen',
  'san_miguel',
  'san_matias',
  'san_bartolome',
  'san_mateo',
  'san_simon_judas',
  'san_justa_rufina',
  'san_magdalena',
  'san_degollacion',
  'san_cecilia',
  'san_vicente',
  'san_agueda',
  'san_exaltacion_cruz',
  'san_julian_basilisa',
  'san_ines',
  'san_cosme_damian',
  'san_martin',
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
  'san_torcuato',
  'san_adrian_natalia',
  'san_marciana',
  'san_felix',
  'san_luciano',
  'san_eulalia_barcelona',
  'san_fabian_sebastian',
  'san_cristobal'
];

// Modelo de datos para representar una fiesta litúrgica
class Fiesta {
  /// Código identificador único de la fiesta (ej: 'cua1', 'pas3', etc.)
  final String codigo;

  /// Nombre de la fiesta en español
  final String nombre_es;

  /// Nombre de la fiesta en inglés
  final String nombre_en;

  /// Nombre de la fiesta en latín
  final String nombre_la;

  /// Tiempo litúrgico al que pertenece (ej: 'cua', 'adv')
  final String tiempo;

  /// Misa diaria: no lleva la preparación antes de la misa (aún no hay ninguna cargada)
  final bool diaria;

  /// Constructor de la clase Fiesta
  Fiesta({
    required this.codigo,
    required this.nombre_es,
    required this.nombre_en,
    required this.nombre_la,
    required this.tiempo,
    this.diaria = false,
  });

  /// Método para obtener el nombre según el idioma
  String getNombreForLanguage(String languageCode) {
    switch (languageCode) {
      case 'es':
        return nombre_es;
      case 'en':
        return nombre_en;
      case 'la':
        return nombre_la;
      default:
        return nombre_es; // Por defecto español
    }
  }

  /// Fábrica para crear una Fiesta a partir de un documento de Firestore
  factory Fiesta.fromFirestore(String id, Map<String, dynamic> data) {
    return Fiesta(
      codigo: id,
      nombre_es: data['nom_es'] ?? '',
      nombre_en: data['nom_en'] ?? '',
      nombre_la: data['nom_la'] ?? '',
      tiempo: data['tiempo'] ?? '',
      diaria: data['diaria'] == true,
    );
  }

  /// Convierte el objeto Fiesta en un mapa JSON (para guardar en caché)
  Map<String, dynamic> toJson() => {
        'codigo': codigo,
        'nombre_es': nombre_es,
        'nombre_en': nombre_en,
        'nombre_la': nombre_la,
        'tiempo': tiempo,
        'diaria': diaria,
      };

  /// Crea una Fiesta a partir de un mapa JSON (al leer de caché local)
  factory Fiesta.fromJson(Map<String, dynamic> json) {
    return Fiesta(
      codigo: json['codigo'],
      nombre_es: json['nombre_es'] ?? '',
      nombre_en: json['nombre_en'] ?? '',
      nombre_la: json['nombre_la'] ?? '',
      tiempo: json['tiempo'],
      diaria: json['diaria'] == true,
    );
  }
}

// --- Nueva función para obtener una fiesta por código ---
Future<Fiesta?> getFiesta(String? codigo) async {
  if (codigo == null || codigo.isEmpty) return null;
  final incluida = await fiestaIncluida(codigo);
  if (incluida != null) return Fiesta.fromFirestore(codigo, incluida.ficha);

  final db = FirebaseFirestore.instance;
  // Ajusta el nombre de la colección si en tu proyecto es otro
  final doc = await db.collection('fiestas').doc(codigo).get();

  if (!doc.exists) return null;
  final data = doc.data() as Map<String, dynamic>;
  return Fiesta.fromFirestore(doc.id, data);
}
