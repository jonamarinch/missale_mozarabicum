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
  'san_cristobal',
  'san_pablo_ermitano',
  'san_antonio_abad',
  'san_juan_crisostomo',
  'san_tomas_aquino',
  'san_gregorio_magno',
  'san_leandro',
  'san_patricio',
  'san_jose',
  'san_cutberto',
  'san_benito',
  'san_isidoro',
  'san_fructuoso_braga',
  'san_atanasio',
  'san_gregorio_nacianceno',
  'san_agustin_canterbury',
  'san_german_paris',
  'san_antonio_padua',
  'san_basilio',
  'san_leon_papa',
  'san_marcial',
  'san_alejo',
  'san_german_auxerre',
  'san_pedro_osma',
  'san_domingo',
  'san_eusebio_presbitero',
  'san_bernardo',
  'san_agustin',
  'san_jeronimo',
  'san_francisco',
  'san_lucas',
  'san_frutos',
  'san_millan',
  'san_bricio',
  'san_eloy',
  'san_nicolas',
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
  'san_batilde',
  'san_dorotea',
  'san_apolonia',
  'san_teodosia',
  'san_domitila',
  'san_potenciana',
  'san_florentina',
  'san_marina',
  'san_margarita',
  'san_praxedes',
  'san_clara',
  'san_obdulia',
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
  'cua1_mie',
  'cua1_vie',
  'cua2_mie',
  'cua2_vie',
  'cua3_mie',
  'cua3_vie',
  'cua4_mie',
  'cua4_vie',
  'cua5_mie',
  'cua5_vie',
  'cua_mie_santo',
  'pas1_lun',
  'pas1_mar',
  'pas1_mie',
  'pas1_jue',
  'pas1_vie',
  'pas1_sab',
  'pen_vigilia',
  'dpe_ante_ayuno',
  'ayuno_nov',
  'san_cipriano',
  'cua_ceniza',
  'cua_ramos',
  'cua_jueves_santo',
  'cua_viernes_santo',
  'pas_vigilia',
  'san_ildefonso',
  'san_conversion_pablo',
  'san_gilberto',
  'san_escolastica',
  'san_adrian'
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
  // El domingo de la octava repite la misa y las horas de la Epifanía: solo cambia el nombre (26/12/2026)
  if (codigo == 'nav4_octava') {
    final epifania = await getFiesta('nav4');
    return epifania == null
        ? null
        : Fiesta(
            codigo: epifania.codigo,
            nombre_es: 'Domingo dentro de la octava de la Epifanía',
            nombre_en: 'Sunday within the octave of the Epiphany',
            nombre_la: 'In Dominico infra octavam Epiphanie',
            tiempo: epifania.tiempo,
            diaria: epifania.diaria,
          );
  }
  // Los domingos que repiten uno de después de Pentecostés (1/1/2027)
  if (RegExp(r'^dpe(\d)_rep$').firstMatch(codigo)?.group(1) case final n?) {
    final domingo = await getFiesta('dpe$n');
    return domingo == null
        ? null
        : Fiesta(
            codigo: domingo.codigo,
            nombre_es: 'Domingo después de Pentecostés (se repite el $n.º)',
            nombre_en: 'Sunday after Pentecost (repeating no. $n)',
            nombre_la: domingo.nombre_la,
            tiempo: domingo.tiempo,
            diaria: domingo.diaria,
          );
  }
  final incluida = await fiestaIncluida(codigo);
  if (incluida != null) return Fiesta.fromFirestore(codigo, incluida.ficha);

  final db = FirebaseFirestore.instance;
  // Ajusta el nombre de la colección si en tu proyecto es otro
  final doc = await db.collection('fiestas').doc(codigo).get();

  if (!doc.exists) return null;
  final data = doc.data() as Map<String, dynamic>;
  return Fiesta.fromFirestore(doc.id, data);
}
