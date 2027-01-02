import 'package:missale_mozarabicum/services/textos_misa.dart';

/// Rótulos de la portada en cada idioma
class TextosPortada {
  final String subtitulo, liturgia, liturgiaDetalle, lecturas, lecturasDetalle, rosario, rosarioDetalle, catecismo;

  /// En la edición original, el rosario católico común
  final String rosarioOriginal, rosarioOriginalDetalle;
  final String pronto, prontoAviso, hoy, manana, proxima, verMisa, verLecturas, verHoras, breviario, breviarioDetalle;
  final String sinConexion;

  const TextosPortada({
    required this.subtitulo,
    required this.liturgia,
    required this.liturgiaDetalle,
    required this.lecturas,
    required this.lecturasDetalle,
    required this.rosario,
    required this.rosarioDetalle,
    required this.rosarioOriginal,
    required this.rosarioOriginalDetalle,
    required this.catecismo,
    required this.pronto,
    required this.prontoAviso,
    required this.hoy,
    required this.manana,
    required this.proxima,
    required this.verMisa,
    required this.verLecturas,
    required this.verHoras,
    required this.breviario,
    required this.breviarioDetalle,
    required this.sinConexion,
  });
}

const _es = TextosPortada(
  subtitulo: 'Rito hispano-mozárabe',
  liturgia: 'Liturgia',
  liturgiaDetalle: 'La Misa completa',
  lecturas: 'Lecturas',
  lecturasDetalle: 'Profecía, Salmo, Apóstol y Evangelio',
  rosario: 'Santo Rosario de Jesús',
  rosarioDetalle: 'Misterios Gozosos, Dolorosos y Gloriosos',
  rosarioOriginal: 'Santo Rosario',
  rosarioOriginalDetalle: 'Misterios Gozosos, Luminosos, Dolorosos y Gloriosos',
  catecismo: 'Catecismo',
  pronto: 'Próximamente',
  prontoAviso: 'Pronto lo tendremos',
  hoy: 'Hoy',
  manana: 'Mañana',
  proxima: 'Próxima celebración',
  verMisa: 'Misa',
  verLecturas: 'Lecturas',
  verHoras: 'Liturgia de las Horas',
  breviario: 'Breviario',
  breviarioDetalle: 'Liturgia de las Horas, 1502',
  sinConexion: 'No se ha podido conectar. Comprueba la conexión y vuelve a intentarlo.',
);

const _en = TextosPortada(
  subtitulo: 'Hispano-Mozarabic Rite',
  liturgia: 'Liturgy',
  liturgiaDetalle: 'The complete Mass',
  lecturas: 'Readings',
  lecturasDetalle: 'Prophecy, Psalm, Apostle and Gospel',
  rosario: 'Holy Rosary of Jesus',
  rosarioDetalle: 'In Spanish',
  rosarioOriginal: 'Holy Rosary',
  rosarioOriginalDetalle: 'In Spanish',
  catecismo: 'Catechism',
  pronto: 'Coming soon',
  prontoAviso: 'We will have it soon',
  hoy: 'Today',
  manana: 'Tomorrow',
  proxima: 'Next celebration',
  verMisa: 'Mass',
  verLecturas: 'Readings',
  verHoras: 'Liturgy of the Hours',
  breviario: 'Breviary',
  breviarioDetalle: 'Liturgy of the Hours, 1502',
  sinConexion: 'Could not connect. Check your connection and try again.',
);

const _la = TextosPortada(
  subtitulo: 'Ritus Hispano-Mozarabicus',
  liturgia: 'Liturgia',
  liturgiaDetalle: 'Missa integra',
  lecturas: 'Lectiones',
  lecturasDetalle: 'Prophetia, Psallendo, Apostolus et Evangelium',
  rosario: 'Sacrum Rosarium Iesu',
  rosarioDetalle: 'Hispanice',
  rosarioOriginal: 'Sacrum Rosarium',
  rosarioOriginalDetalle: 'Hispanice',
  catecismo: 'Catechismus',
  pronto: 'Mox',
  prontoAviso: 'Mox aderit',
  hoy: 'Hodie',
  manana: 'Cras',
  proxima: 'Proxima celebratio',
  verMisa: 'Missa',
  verLecturas: 'Lectiones',
  verHoras: 'Officium divinum',
  breviario: 'Breviarium',
  breviarioDetalle: 'Officium divinum, 1502',
  sinConexion: 'Conexio deest.',
);

TextosPortada textosPortada(String idioma) => switch (idioma) { 'en' => _en, 'la' => _la, _ => _es };

/// Nombre de cada parte de la misa y, entre paréntesis en español, el que le da el usuario
({String titulo, String detalle}) nombreParte(ParteMisa parte, String idioma) => switch ((idioma, parte)) {
      ('en', ParteMisa.preparacion) => (titulo: 'Preparation before Mass', detalle: ''),
      ('en', ParteMisa.palabra) => (titulo: 'Office of the Mass', detalle: 'Liturgy of the Word'),
      ('en', ParteMisa.fieles) => (titulo: 'Mass of the Faithful', detalle: 'Liturgy of the Eucharist'),
      ('la', ParteMisa.preparacion) => (titulo: 'Preparatio Misse', detalle: ''),
      ('la', ParteMisa.palabra) => (titulo: 'Ad Missam Officium', detalle: ''),
      ('la', ParteMisa.fieles) => (titulo: 'Missa Fidelium', detalle: ''),
      (_, ParteMisa.preparacion) => (titulo: 'Preparación antes de la Misa', detalle: ''),
      (_, ParteMisa.palabra) => (titulo: 'Oficio de la Misa', detalle: 'Liturgia de la Palabra'),
      (_, ParteMisa.fieles) => (titulo: 'Misa de los Fieles', detalle: 'Liturgia Eucarística'),
    };
