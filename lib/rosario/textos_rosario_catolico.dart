// Textos del Santo Rosario católico común, el de la edición original (petición del usuario, 2/1/2027).
// Oraciones del Compendio del Catecismo; títulos, días y letanías de las páginas del rosario de vatican.va.
// Las lecturas de los misterios que también están en el Rosario de Jesús son las mismas.
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';

const credoCatolico = <Linea>[
  (
    voz: Voz.c,
    texto: 'Creo en Dios, Padre todopoderoso,\nCreador del cielo y de la tierra.\n\n'
        'Creo en Jesucristo, su único Hijo, nuestro Señor,\nque fue concebido por obra y gracia del Espíritu Santo,\n'
        'nació de Santa María Virgen,\npadeció bajo el poder de Poncio Pilato,\nfue crucificado, muerto y sepultado,\n'
        'descendió a los infiernos,\nal tercer día resucitó de entre los muertos,\n'
        'subió a los cielos\ny está sentado a la derecha de Dios, Padre todopoderoso.\n'
        'Desde allí ha de venir a juzgar a vivos y muertos.\n\n'
        'Creo en el Espíritu Santo,\nla santa Iglesia católica,\nla comunión de los santos,\n'
        'el perdón de los pecados,\nla resurrección de la carne\ny la vida eterna.'
  ),
  (voz: Voz.p, texto: 'Amén.'),
];

const padreNuestroCatolico = <Linea>[
  (
    voz: Voz.c,
    texto: 'Padre nuestro, que estás en el cielo, santificado sea tu Nombre; venga a nosotros tu reino; '
        'hágase tu voluntad en la tierra como en el cielo.'
  ),
  (
    voz: Voz.p,
    texto: 'Danos hoy nuestro pan de cada día; perdona nuestras ofensas, como también nosotros perdonamos a los que '
        'nos ofenden; no nos dejes caer en la tentación, y líbranos del mal. Amén.'
  ),
];

const aveMaria = <Linea>[
  (
    voz: Voz.c,
    texto: 'Dios te salve, María, llena eres de gracia; el Señor es contigo. Bendita tú eres entre todas las mujeres, '
        'y bendito es el fruto de tu vientre, Jesús.'
  ),
  (
    voz: Voz.p,
    texto: 'Santa María, Madre de Dios, ruega por nosotros, pecadores, ahora y en la hora de nuestra muerte. Amén.'
  ),
];

/// Con la oración de Fátima detrás (petición del usuario, 2/1/2027), como la da el santuario (fatima.pt)
const gloriaCatolico = <Linea>[
  (voz: Voz.c, texto: 'Gloria al Padre, y al Hijo, y al Espíritu Santo.'),
  (voz: Voz.p, texto: 'Como era en el principio, ahora y siempre, por los siglos de los siglos. Amén.'),
  (voz: Voz.c, texto: 'Oh Jesús mío, perdónanos, líbranos del fuego del infierno;'),
  (voz: Voz.p, texto: 'lleva al cielo a todas las almas, especialmente a las más necesitadas.'),
];

const salve = <Linea>[
  (
    voz: Voz.c,
    texto: 'Dios te salve, Reina y Madre de misericordia, vida, dulzura y esperanza nuestra; Dios te salve.'
  ),
  (
    voz: Voz.p,
    texto: 'A ti llamamos los desterrados hijos de Eva; a ti suspiramos, gimiendo y llorando, en este valle de '
        'lágrimas. Ea, pues, Señora, abogada nuestra, vuelve a nosotros esos tus ojos misericordiosos; y, después de '
        'este destierro, muéstranos a Jesús, fruto bendito de tu vientre. ¡Oh, clementísima, oh piadosa, oh dulce '
        'Virgen María!'
  ),
];

const oracionFinal = <Linea>[
  (voz: Voz.c, texto: 'Ruega por nosotros, Santa Madre de Dios,'),
  (voz: Voz.p, texto: 'para que seamos dignos de alcanzar las promesas de Nuestro Señor Jesucristo.'),
  (
    voz: Voz.c,
    texto: 'Oremos. Oh Dios, cuyo Hijo por medio de su vida, muerte y resurrección, nos otorgó los premios de la vida '
        'eterna, te rogamos que, venerando humildemente los misterios del Rosario de la Santísima Virgen María, '
        'imitemos lo que contienen y consigamos lo que nos prometen. Por Jesucristo, nuestro Señor.'
  ),
  (voz: Voz.p, texto: 'Amén.'),
];

const _ruega = 'Ruega por nosotros.';
const _piedad = 'Ten piedad de nosotros.';

/// Letanías de la Virgen (lauretanas), con las tres invocaciones añadidas en 2020
const letaniasVirgen = <List<(String, String)>>[
  [
    ('Señor, ten piedad.', 'Señor, ten piedad.'),
    ('Cristo, ten piedad.', 'Cristo, ten piedad.'),
    ('Señor, ten piedad.', 'Señor, ten piedad.'),
    ('Cristo, óyenos.', 'Cristo, óyenos.'),
    ('Cristo, escúchanos.', 'Cristo, escúchanos.'),
    ('Dios, Padre celestial,', _piedad),
    ('Dios, Hijo, Redentor del mundo,', _piedad),
    ('Dios, Espíritu Santo,', _piedad),
    ('Santísima Trinidad, un solo Dios,', _piedad),
  ],
  [
    ('Santa María,', _ruega),
    ('Santa Madre de Dios,', _ruega),
    ('Santa Virgen de las vírgenes,', _ruega),
    ('Madre de Cristo,', _ruega),
    ('Madre de la Iglesia,', _ruega),
    ('Madre de la misericordia,', _ruega),
    ('Madre de la divina gracia,', _ruega),
    ('Madre de la esperanza,', _ruega),
    ('Madre purísima,', _ruega),
    ('Madre castísima,', _ruega),
    ('Madre siempre virgen,', _ruega),
  ],
  [
    ('Madre inmaculada,', _ruega),
    ('Madre amable,', _ruega),
    ('Madre admirable,', _ruega),
    ('Madre del buen consejo,', _ruega),
    ('Madre del Creador,', _ruega),
    ('Madre del Salvador,', _ruega),
    ('Virgen prudentísima,', _ruega),
    ('Virgen digna de veneración,', _ruega),
    ('Virgen digna de alabanza,', _ruega),
    ('Virgen poderosa,', _ruega),
    ('Virgen clemente,', _ruega),
    ('Virgen fiel,', _ruega),
  ],
  [
    ('Espejo de justicia,', _ruega),
    ('Trono de la sabiduría,', _ruega),
    ('Causa de nuestra alegría,', _ruega),
    ('Vaso espiritual,', _ruega),
    ('Vaso digno de honor,', _ruega),
    ('Vaso de insigne devoción,', _ruega),
    ('Rosa mística,', _ruega),
    ('Torre de David,', _ruega),
    ('Torre de marfil,', _ruega),
  ],
  [
    ('Casa de oro,', _ruega),
    ('Arca de la Alianza,', _ruega),
    ('Puerta del cielo,', _ruega),
    ('Estrella de la mañana,', _ruega),
    ('Salud de los enfermos,', _ruega),
    ('Refugio de los pecadores,', _ruega),
    ('Consuelo de los migrantes,', _ruega),
    ('Consoladora de los afligidos,', _ruega),
    ('Auxilio de los cristianos,', _ruega),
  ],
  [
    ('Reina de los Ángeles,', _ruega),
    ('Reina de los Patriarcas,', _ruega),
    ('Reina de los Profetas,', _ruega),
    ('Reina de los Apóstoles,', _ruega),
    ('Reina de los Mártires,', _ruega),
    ('Reina de los Confesores,', _ruega),
    ('Reina de las Vírgenes,', _ruega),
    ('Reina de todos los Santos,', _ruega),
    ('Reina concebida sin pecado original,', _ruega),
    ('Reina asunta a los Cielos,', _ruega),
    ('Reina del Santísimo Rosario,', _ruega),
    ('Reina de la familia,', _ruega),
    ('Reina de la paz,', _ruega),
  ],
  [
    ('Cordero de Dios, que quitas el pecado del mundo,', 'Perdónanos, Señor.'),
    ('Cordero de Dios, que quitas el pecado del mundo,', 'Escúchanos, Señor.'),
    ('Cordero de Dios, que quitas el pecado del mundo,', 'Ten misericordia de nosotros.'),
  ],
];

Misterio _con(String titulo, SerieMisterios serie, int i) =>
    Misterio(titulo, serie.misterios[i].cita, serie.misterios[i].lectura);

final gozososCatolico = SerieMisterios('c_gozosos', 'Misterios Gozosos', [
  _con('La Encarnación del Hijo de Dios', gozosos, 0),
  _con('La Visitación de Nuestra Señora a su prima Santa Isabel', gozosos, 1),
  _con('El Nacimiento del Hijo de Dios', gozosos, 2),
  _con('La Presentación de Jesús en el Templo', gozosos, 3),
  _con('El Niño Jesús perdido y hallado en el Templo', gozosos, 4),
], catolico: true);

const luminososCatolico = SerieMisterios('c_luminosos', 'Misterios Luminosos', [
  Misterio(
    'El Bautismo en el Jordán',
    'Mateo 3:16-17',
    'Bautizado Jesús, salió luego del agua; y en esto se abrieron los cielos y vio al Espíritu de Dios que bajaba en '
        'forma de paloma y venía sobre él. Y una voz que salía de los cielos decía: «Este es mi Hijo amado, en quien '
        'me complazco».',
  ),
  Misterio(
    'Las bodas de Caná',
    'Juan 2:1-5',
    'Tres días después se celebraba una boda en Caná de Galilea y estaba allí la madre de Jesús. Fue invitado también a '
        'la boda Jesús con sus discípulos. Y, como faltara vino, porque se había acabado el vino de la boda, le dice a '
        'Jesús su madre: «No tienen vino».\n\n'
        'Jesús le responde: «¿Qué tengo yo contigo, mujer? Todavía no ha llegado mi hora». Dice su madre a los '
        'sirvientes: «Haced lo que él os diga».',
  ),
  Misterio(
    'El anuncio del Reino de Dios',
    'Marcos 1:15',
    '«El tiempo se ha cumplido y el Reino de Dios está cerca; convertíos y creed en el Evangelio».',
  ),
  Misterio(
    'La Transfiguración',
    'Mateo 17:1-2',
    'Seis días después, Jesús tomó consigo a Pedro, a Santiago y a su hermano Juan, y los llevó aparte, a un monte alto. '
        'Y se transfiguró delante de ellos: su rostro se puso brillante como el sol y sus vestidos se volvieron blancos '
        'como la luz.',
  ),
  Misterio(
    'La institución de la Eucaristía',
    'Mateo 26:26',
    'Mientras estaban comiendo, tomó Jesús pan y lo bendijo, lo partió y, dándoselo a sus discípulos, dijo: «Tomad, '
        'comed, este es mi cuerpo».',
  ),
], catolico: true);

final dolorososCatolico = SerieMisterios('c_dolorosos', 'Misterios Dolorosos', [
  _con('La oración en el Huerto', dolorosos, 0),
  _con('La flagelación de Jesús atado a la columna', dolorosos, 1),
  _con('La coronación de espinas', dolorosos, 2),
  _con('Jesús con la Cruz a cuestas camino del Calvario', dolorosos, 3),
  _con('La crucifixión y muerte de Jesús', dolorosos, 4),
], catolico: true);

final gloriososCatolico = SerieMisterios('c_gloriosos', 'Misterios Gloriosos', [
  _con('La Resurrección del Hijo de Dios', gloriosos, 0),
  _con('La Ascensión del Señor al cielo', gloriosos, 1),
  _con('La venida del Espíritu Santo', gloriosos, 2),
  const Misterio(
    'La Asunción de María al cielo',
    'Lucas 1:48-49',
    '«Todas las generaciones me llamarán bienaventurada porque el Señor ha hecho obras grandes en mí».',
  ),
  const Misterio(
    'La coronación de María como Reina y Señora de todo lo creado',
    'Apocalipsis 12:1',
    'Una gran señal apareció en el cielo: una mujer, vestida de sol, con la luna bajo sus pies, y una corona de doce '
        'estrellas sobre su cabeza.',
  ),
], catolico: true);

final seriesCatolico = [gozososCatolico, luminososCatolico, dolorososCatolico, gloriososCatolico];
