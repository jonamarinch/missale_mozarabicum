// Textos del Santo Rosario de Jesús, de las presentaciones de la parroquia (12/12/2026).
// En lugar del avemaría se reza la oración de Jesús. El Credo es el Apostólico.
// Añadido a las presentaciones: «Para meditar» de cada misterio, el versículo 38 de la Anunciación
// (la cita ya lo incluía) y, en las letanías, las súplicas y el final tradicionales.

/// Quién dice cada línea: C dirige, P responde. En los misterios pares se cambian los papeles.
enum Voz { c, p }

typedef Linea = ({Voz voz, String texto});

class Misterio {
  final String titulo, cita, lectura, meditacion;
  const Misterio(this.titulo, this.cita, this.lectura, this.meditacion);
}

class SerieMisterios {
  final String codigo, nombre;
  final List<Misterio> misterios;
  const SerieMisterios(this.codigo, this.nombre, this.misterios);
}

const ordinales = ['Primer', 'Segundo', 'Tercer', 'Cuarto', 'Quinto'];

const senalDeLaCruz = <Linea>[
  (voz: Voz.c, texto: 'En el nombre del Padre y (✠) del Hijo y del Espíritu Santo.'),
  (voz: Voz.p, texto: 'Amén.'),
];

const credo = <Linea>[
  (
    voz: Voz.c,
    texto: 'Creo en Dios Padre todopoderoso,\nCreador del cielo y de la tierra.\n\n'
        'Y en Jesucristo, su único Hijo, nuestro Señor;\nque fue concebido por obra del Espíritu Santo,\n'
        'nació de la Virgen María;\npadeció bajo el poder de Poncio Pilatos,\nfue crucificado, muerto y sepultado;\n'
        'descendió a los infiernos;\nal tercer día resucitó de entre los muertos;\n'
        'subió a los cielos\ny está sentado a la diestra de Dios Padre todopoderoso;\n'
        'y desde allí ha de venir a juzgar\na los vivos y a los muertos.\n\n'
        'Creo en el Espíritu Santo;\nla Santa Iglesia católica,\nla comunión de los santos;\n'
        'el perdón de los pecados,\nla resurrección de la carne\ny (✠) la vida perdurable.'
  ),
  (voz: Voz.p, texto: 'Amén.'),
];

const padreNuestro = <Linea>[
  (
    voz: Voz.c,
    texto: 'Padre nuestro, que estás en el cielo, santificado sea tu Nombre; venga a nosotros tu reino, '
        'hágase tu voluntad, así en la tierra como en el cielo.'
  ),
  (
    voz: Voz.p,
    texto: 'El pan nuestro de cada día dánosle hoy; y perdónanos nuestras deudas, así como nosotros perdonamos '
        'a nuestros deudores; y no nos dejes caer en la tentación, (✠) mas líbranos del mal. Amén.'
  ),
];

const oracionDeJesus = <Linea>[
  (voz: Voz.c, texto: 'Señor Jesucristo, Hijo de Dios,'),
  (voz: Voz.p, texto: 'ten piedad de mí, pecador.'),
];

const gloria = <Linea>[
  (voz: Voz.c, texto: '(✠) Gloria sea al Padre, y al Hijo y al Espíritu Santo.'),
  (voz: Voz.p, texto: 'Como era en el principio, y ahora, y siempre: y por los siglos de los siglos. Amén.'),
];

const magnificat = <Linea>[
  (
    voz: Voz.c,
    texto: 'Proclama mi alma la grandeza del Señor, se alegra mi espíritu en Dios, mi salvador; '
        'porque ha mirado la humillación de su esclava.'
  ),
  (
    voz: Voz.p,
    texto: 'Desde ahora me felicitarán todas las generaciones, porque el Poderoso ha hecho obras grandes por mí: '
        'su nombre es santo, y su misericordia llega a sus fieles de generación en generación.'
  ),
  (
    voz: Voz.c,
    texto: 'Él hace proezas con su brazo: dispersa a los soberbios de corazón, derriba del trono a los poderosos '
        'y enaltece a los humildes, a los hambrientos los colma de bienes y a los ricos los despide vacíos.'
  ),
  (
    voz: Voz.p,
    texto: 'Auxilia a Israel, su siervo, acordándose de su misericordia —como lo había prometido a nuestros '
        'padres— en favor de Abraham y su descendencia por siempre.'
  ),
];

/// Letanías: invocación y respuesta, por partes
typedef ParteLetania = ({String nombre, List<(String, String)> invocaciones});

const _libranos = 'Líbranos, buen Señor.';
const _auxilianos = 'Auxílianos, buen Señor.';
const _oyenos = 'Te rogamos, óyenos.';

const letanias = <ParteLetania>[
  (
    nombre: 'Invocación',
    invocaciones: [
      ('Señor, ten piedad de nosotros.', 'Señor, ten piedad de nosotros.'),
      ('Cristo, ten piedad de nosotros.', 'Cristo, ten piedad de nosotros.'),
      ('Señor, ten piedad de nosotros.', 'Señor, ten piedad de nosotros.'),
      ('¡Oh Cristo, óyenos!', '¡Oh Cristo, óyenos!'),
      ('¡Oh Dios, Padre Celestial!', 'Ten piedad de nosotros.'),
      ('¡Oh Dios, Hijo, Redentor del mundo!', 'Ten piedad de nosotros.'),
      ('¡Oh Dios, Espíritu Santo!', 'Ten piedad de nosotros.'),
    ],
  ),
  (
    nombre: 'Líbranos, buen Señor',
    invocaciones: [
      ('Sé propicio a nosotros.', 'Perdónanos, buen Señor.'),
      ('Sé propicio a nosotros.', 'Ayúdanos, buen Señor.'),
      ('De todo pecado.', _libranos),
      ('De todo error.', _libranos),
      ('De todo mal.', _libranos),
      ('De las astucias y los asaltos del diablo.', _libranos),
      ('De una muerte en pecado o desesperación.', _libranos),
      ('De epidemia y hambre.', _libranos),
      ('De plagas y de guerras.', _libranos),
      ('De sedición y rebelión.', _libranos),
      ('De inseguridad económica y social.', _libranos),
      ('De rayos y tempestades.', _libranos),
      ('De sequías y terremotos.', _libranos),
      ('De toda calamidad por fuego y agua.', _libranos),
      ('Y de la muerte eterna.', _libranos),
    ],
  ),
  (
    nombre: 'Auxílianos, buen Señor',
    invocaciones: [
      ('Por el misterio de tu santa encarnación.', _auxilianos),
      ('Por tu santa natividad.', _auxilianos),
      ('Por tu bautismo, ayuno y tentación.', _auxilianos),
      ('Por tu agonía y sudor de sangre.', _auxilianos),
      ('Por tu preciosa muerte y sepultura.', _auxilianos),
      ('Por tu gloriosa resurrección y ascensión.', _auxilianos),
      ('Y por la venida del Espíritu Santo.', _auxilianos),
      ('En todo tiempo de tribulación.', _auxilianos),
      ('En todo tiempo de prosperidad.', _auxilianos),
      ('En la hora de nuestra muerte.', _auxilianos),
      ('Y en el día de nuestro juicio.', _auxilianos),
      ('Nosotros pobres pecadores te suplicamos.', 'Que nos oigas, buen Señor.'),
    ],
  ),
  (
    nombre: 'Súplicas',
    invocaciones: [
      ('Que guíes y gobiernes a tu santa Iglesia.', _oyenos),
      ('Que guardes a sus pastores en la sana doctrina y en santidad de vida.', _oyenos),
      ('Que levantes a los caídos y fortalezcas a los que están en pie.', _oyenos),
      ('Que des a todos los pueblos paz y concordia.', _oyenos),
      ('Que consueles a los afligidos y a los que están en peligro.', _oyenos),
      ('Que cuides de los niños, de los enfermos y de los que están solos.', _oyenos),
      ('Que perdones a nuestros enemigos y conviertas su corazón.', _oyenos),
      ('Que nos des los frutos de la tierra.', _oyenos),
      ('Y que tengas misericordia de todos.', _oyenos),
    ],
  ),
  (
    nombre: 'Cordero de Dios',
    invocaciones: [
      ('Cordero de Dios, que quitas el pecado del mundo.', 'Ten piedad de nosotros.'),
      ('Cordero de Dios, que quitas el pecado del mundo.', 'Ten piedad de nosotros.'),
      ('Cordero de Dios, que quitas el pecado del mundo.', 'Danos tu paz.'),
    ],
  ),
];

const bendicion = <Linea>[
  (voz: Voz.c, texto: 'El Señor nos bendiga (✠), nos guarde de todo mal y nos lleve a la vida eterna.'),
  (voz: Voz.p, texto: 'Amén.'),
  (voz: Voz.c, texto: 'Podéis ir en paz.'),
  (voz: Voz.p, texto: 'Demos gracias a Dios.'),
];

const gozosos = SerieMisterios('gozosos', 'Misterios Gozosos', [
  Misterio(
    'La Anunciación',
    'Lucas 1:26-33.38',
    'Al sexto mes fue enviado por Dios el ángel Gabriel a una ciudad de Galilea, llamada Nazaret, a una virgen '
        'desposada con un hombre llamado José, de la casa de David; el nombre de la virgen era María.\n\n'
        'Y entrando, le dijo: «Alégrate, llena de gracia, el Señor está contigo». Ella se conturbó por estas palabras, '
        'y discurría qué significaría aquel saludo.\n\n'
        'El ángel le dijo: «No temas, María, porque has hallado gracia delante de Dios; vas a concebir en el seno y vas '
        'a dar a luz un hijo, a quien pondrás por nombre Jesús. Él será grande y será llamado Hijo del Altísimo, y el '
        'Señor Dios le dará el trono de David, su padre; reinará sobre la casa de Jacob por los siglos y su reino no '
        'tendrá fin».\n\n'
        'Dijo María: «He aquí la esclava del Señor; hágase en mí según tu palabra». Y el ángel se retiró de ella.',
    'La Palabra se hace carne. Señor, que nuestro corazón te diga que sí, como María.',
  ),
  Misterio(
    'La Visitación',
    'Lucas 1:39-45',
    'En aquellos días, se levantó María y se fue con prontitud a la región montañosa, a una ciudad de Judá; entró en '
        'casa de Zacarías y saludó a Isabel.\n\n'
        'Y sucedió que, en cuanto oyó Isabel el saludo de María, saltó de gozo el niño en su seno, e Isabel quedó llena '
        'de Espíritu Santo; y exclamando con gran voz, dijo:\n\n'
        '«Bendita tú entre las mujeres y bendito el fruto de tu seno; y ¿de dónde a mí que la madre de mi Señor venga a '
        'mí? Porque, apenas llegó a mis oídos la voz de tu saludo, saltó de gozo el niño en mi seno. ¡Feliz la que ha '
        'creído que se cumplirían las cosas que le fueron dichas de parte del Señor!».',
    'Donde llega Jesús, llega la alegría. Señor, haznos prontos para servir.',
  ),
  Misterio(
    'La Natividad',
    'Lucas 2:6-12',
    'Y sucedió que, mientras ellos estaban allí, se le cumplieron los días del alumbramiento, y dio a luz a su hijo '
        'primogénito, le envolvió en pañales y le acostó en un pesebre, porque no tenían sitio en el alojamiento.\n\n'
        'Había en la misma comarca unos pastores, que dormían al raso y vigilaban por turno durante la noche su rebaño. '
        'Se les presentó el Ángel del Señor, y la gloria del Señor los envolvió en su luz; y se llenaron de temor.\n\n'
        'El ángel les dijo: «No temáis, pues os anuncio una gran alegría, que lo será para todo el pueblo: os ha nacido '
        'hoy, en la ciudad de David, un salvador, que es el Cristo Señor; y esto os servirá de señal: encontraréis un '
        'niño envuelto en pañales y acostado en un pesebre».',
    'Dios se hace pequeño y pobre por nosotros. Señor, nace hoy en nuestra vida.',
  ),
  Misterio(
    'La Presentación',
    'Lucas 2:25-32',
    'Había en Jerusalén un hombre llamado Simeón, hombre honrado y piadoso, que esperaba la liberación de Israel y se '
        'guiaba por el Espíritu Santo. Le había comunicado el Espíritu Santo que no moriría sin antes haber visto al '
        'Mesías del Señor.\n\n'
        'Movido por el mismo Espíritu, se dirigió al templo. Cuando los padres introducían al niño Jesús para cumplir '
        'con él lo mandado en la ley, Simeón lo tomó en brazos y bendijo a Dios diciendo:\n\n'
        '«Ahora, Señor, según tu palabra, dejas libre y en paz a tu siervo, porque mis ojos han visto a tu salvador, que '
        'has dispuesto ante todos los pueblos como luz revelada a los paganos y como gloria de tu pueblo Israel».',
    'Cristo es la luz de todos los pueblos. Señor, que nuestros ojos reconozcan tu salvación.',
  ),
  Misterio(
    'Jesús perdido y hallado en el templo',
    'Lucas 2:41-50',
    'Por las fiestas de Pascua iban sus padres todos los años a Jerusalén. Cuando cumplió doce años, subieron a la '
        'fiesta según costumbre. Al terminar ésta, mientras ellos se volvían, el niño Jesús se quedó en Jerusalén, sin '
        'que sus padres lo supieran.\n\n'
        'Pensando que iba en la caravana, hicieron un día de camino y se pusieron a buscarlo entre los parientes y los '
        'conocidos. Al no encontrarlo, regresaron a buscarlo a Jerusalén.\n\n'
        'Al cabo de tres días lo encontraron en el templo, sentado en medio de los doctores de la ley, escuchándolos y '
        'haciéndoles preguntas. Y todos los que lo oían estaban atónitos ante su inteligencia y sus respuestas.\n\n'
        'Al verlo, se quedaron desconcertados, y su madre le dijo: «Hijo, ¿por qué nos has hecho esto? Mira que tu padre '
        'y yo te buscábamos angustiados». Él replicó: «¿Por qué me buscabais? ¿No sabíais que yo debo estar en la casa '
        'de mi Padre?». Ellos no entendieron lo que les dijo.',
    'Jesús está en la casa de su Padre. Señor, que te busquemos hasta encontrarte.',
  ),
]);

const dolorosos = SerieMisterios('dolorosos', 'Misterios Dolorosos', [
  Misterio(
    'La agonía en el huerto',
    'Lucas 22:39-46',
    'Y saliendo, se fue, como solía, al monte de los Olivos; y sus discípulos también le siguieron. Cuando llegó a aquel '
        'lugar, les dijo: «Orad que no entréis en tentación».\n\n'
        'Y él se apartó de ellos a distancia como de un tiro de piedra; y puesto de rodillas oró, diciendo: «Padre, si '
        'quieres, pasa de mí esta copa; pero no se haga mi voluntad, sino la tuya».\n\n'
        'Y se le apareció un ángel del cielo para fortalecerle. Y estando en agonía, oraba más intensamente; y era su '
        'sudor como grandes gotas de sangre que caían hasta la tierra.\n\n'
        'Cuando se levantó de la oración, y vino a sus discípulos, los halló durmiendo a causa de la tristeza; y les '
        'dijo: «¿Por qué dormís? Levantaos, y orad para que no entréis en tentación».',
    'Jesús ora en la angustia. Señor, enséñanos a decir: hágase tu voluntad.',
  ),
  Misterio(
    'La flagelación',
    'Marcos 15:6-15',
    'Ahora bien, en el día de la fiesta les soltaba un preso, cualquiera que pidiesen. Y había uno que se llamaba '
        'Barrabás, preso con sus compañeros de motín que habían cometido homicidio en una revuelta. Y viniendo la '
        'multitud, comenzó a pedir que hiciese como siempre les había hecho.\n\n'
        'Y Pilato les respondió diciendo: «¿Queréis que os suelte al Rey de los judíos?». Porque conocía que por envidia '
        'le habían entregado los principales sacerdotes. Mas los principales sacerdotes incitaron a la multitud para que '
        'les soltase más bien a Barrabás.\n\n'
        'Respondiendo Pilato, les dijo otra vez: «¿Qué, pues, queréis que haga del que llamáis Rey de los judíos?». Y '
        'ellos volvieron a dar voces: «¡Crucifícale!». Pilato les decía: «¿Pues qué mal ha hecho?». Pero ellos gritaban '
        'aún más: «¡Crucifícale!».\n\n'
        'Y Pilato, queriendo satisfacer al pueblo, les soltó a Barrabás, y entregó a Jesús, después de azotarle, para '
        'que fuese crucificado.',
    'El inocente ocupa el lugar del culpable. Señor, por tus heridas, sánanos.',
  ),
  Misterio(
    'La coronación de espinas',
    'Juan 19:1-8',
    'Entonces Pilato tomó a Jesús y mandó que lo azotaran. Y los soldados le pusieron en la cabeza una corona de '
        'espinas que habían trenzado y lo vistieron con un manto de púrpura. Y se acercaban a él y le decían: «Salve, '
        'Rey de los judíos». Y le daban bofetadas.\n\n'
        'Pilato salió otra vez fuera y les dijo: «Mirad, os lo voy a sacar para que sepáis que no encuentro en él culpa '
        'alguna». Entonces Jesús salió fuera llevando la corona de espinas y el manto de púrpura. Y Pilato les dijo: '
        '«Aquí tenéis al hombre».\n\n'
        'Cuando le vieron los príncipes de los sacerdotes y los servidores, gritaron: «¡Crucifícalo, crucifícalo!». '
        'Pilato les respondió: «Tomadlo vosotros y crucificadlo porque yo no encuentro culpa en él».\n\n'
        'Los judíos contestaron: «Nosotros tenemos una Ley, y según la Ley debe morir porque se ha hecho Hijo de Dios». '
        'Cuando oyó Pilato estas palabras tuvo más miedo.',
    'El Rey del cielo recibe burlas por corona. Señor, reina en nosotros con tu humildad.',
  ),
  Misterio(
    'Jesús con la cruz',
    'Juan 19:16-22',
    'Entonces se lo entregó para que lo crucificaran. Y se llevaron a Jesús. Y, cargando con la cruz, salió hacia el '
        'lugar que se llama la Calavera, en hebreo Gólgota. Allí le crucificaron con otros dos, uno a cada lado de '
        'Jesús.\n\n'
        'Pilato mandó escribir el título y lo hizo poner sobre la cruz. Estaba escrito: «Jesús Nazareno, el Rey de los '
        'judíos». Muchos de los judíos leyeron este título, pues el lugar donde Jesús fue crucificado se hallaba cerca '
        'de la ciudad. Y estaba escrito en hebreo, en latín y en griego.\n\n'
        'Los príncipes de los sacerdotes de los judíos decían a Pilato: «No escribas: “El Rey de los judíos”, sino que '
        'él dijo: “Yo soy Rey de los judíos”». «Lo que he escrito, escrito está», contestó Pilato.',
    'Jesús carga con la cruz. Señor, danos fuerza para seguirte con la nuestra.',
  ),
  Misterio(
    'La crucifixión',
    'Juan 19:25-30',
    'Estaban junto a la cruz de Jesús su madre, y la hermana de su madre, María mujer de Cleofas, y María Magdalena. '
        'Cuando vio Jesús a su madre, y al discípulo a quien él amaba, que estaba presente, dijo a su madre: «Mujer, he '
        'ahí tu hijo». Después dijo al discípulo: «He ahí tu madre». Y desde aquella hora el discípulo la recibió en su '
        'casa.\n\n'
        'Después de esto, sabiendo Jesús que ya todo estaba consumado, dijo, para que la Escritura se cumpliese: «Tengo '
        'sed». Y estaba allí una vasija llena de vinagre; entonces ellos empaparon en vinagre una esponja, y poniéndola '
        'en un hisopo, se la acercaron a la boca.\n\n'
        'Cuando Jesús hubo tomado el vinagre, dijo: «Consumado es». Y habiendo inclinado la cabeza, entregó el espíritu.',
    'Todo está cumplido. Señor, acuérdate de nosotros en tu reino.',
  ),
]);

const gloriosos = SerieMisterios('gloriosos', 'Misterios Gloriosos', [
  Misterio(
    'La Resurrección',
    'Marcos 16:1-7',
    'Pasado el día de reposo, María Magdalena, María, la madre de Jacobo, y Salomé, compraron especias aromáticas para ir '
        'a ungirle. Y muy de mañana, el primer día de la semana, llegaron al sepulcro cuando el sol ya había salido.\n\n'
        'Y se decían unas a otras: «¿Quién nos removerá la piedra de la entrada del sepulcro?». Cuando levantaron los '
        'ojos, vieron que la piedra, aunque era sumamente grande, había sido removida. Y entrando en el sepulcro, vieron '
        'a un joven sentado al lado derecho, vestido con ropaje blanco; y ellas se asustaron.\n\n'
        'Pero él les dijo: «No os asustéis; buscáis a Jesús nazareno, el crucificado. Ha resucitado, no está aquí; mirad '
        'el lugar donde le pusieron. Pero id, decid a sus discípulos y a Pedro: “Él va delante de vosotros a Galilea; '
        'allí le veréis, tal como os dijo”».',
    'La piedra está removida: Cristo vive. Señor, danos una esperanza que no muera.',
  ),
  Misterio(
    'La Ascensión',
    'Lucas 24:45-53',
    'Entonces les abrió la mente para que comprendieran las Escrituras, y les dijo: «Así está escrito, que el Cristo '
        'padeciera y resucitara de entre los muertos al tercer día; y que en su nombre se predicara el arrepentimiento '
        'para el perdón de los pecados a todas las naciones, comenzando desde Jerusalén.\n\n'
        'Vosotros sois testigos de estas cosas. Y he aquí, yo enviaré sobre vosotros la promesa de mi Padre; pero '
        'vosotros, permaneced en la ciudad hasta que seáis investidos con poder de lo alto».\n\n'
        'Entonces los condujo fuera de la ciudad, hasta cerca de Betania, y alzando sus manos, los bendijo. Y aconteció '
        'que mientras los bendecía, se separó de ellos y fue llevado arriba al cielo. Ellos, después de adorarle, '
        'regresaron a Jerusalén con gran gozo, y estaban siempre en el templo alabando a Dios.',
    'Cristo sube al cielo bendiciéndonos. Señor, haznos testigos tuyos.',
  ),
  Misterio(
    'Pentecostés',
    'Hechos 2:1-8.11b',
    'Al llegar el día de Pentecostés, estaban todos reunidos en un mismo lugar. De repente vino del cielo un ruido como '
        'el de una ráfaga de viento impetuoso, que llenó toda la casa en la que se encontraban. Se les aparecieron unas '
        'lenguas como de fuego que se repartieron y se posaron sobre cada uno de ellos; quedaron todos llenos del '
        'Espíritu Santo y se pusieron a hablar en otras lenguas, según el Espíritu les concedía expresarse.\n\n'
        'Había en Jerusalén hombres piadosos, que allí residían, venidos de todas las naciones que hay bajo el cielo. Al '
        'producirse aquel ruido la gente se congregó y se llenó de estupor al oírles hablar cada uno en su propia '
        'lengua.\n\n'
        'Estupefactos y admirados decían: «¿Es que no son galileos todos estos que están hablando? Pues ¿cómo cada uno '
        'de nosotros les oímos en nuestra propia lengua nativa? Todos les oímos hablar en nuestra lengua las maravillas '
        'de Dios».',
    'El Espíritu reúne lo que estaba disperso. Señor, enciende en nosotros el fuego de tu amor.',
  ),
  Misterio(
    'La comunión de los santos',
    '1ª Corintios 12:23-27',
    'Y a aquellos del cuerpo que nos parecen menos dignos, a éstos vestimos más dignamente; y los que en nosotros son '
        'menos decorosos, se tratan con más decoro. Porque los que en nosotros son más decorosos, no tienen necesidad; '
        'pero Dios ordenó el cuerpo, dando más abundante honor al que le faltaba, para que no haya desavenencia en el '
        'cuerpo, sino que los miembros todos se preocupen los unos por los otros.\n\n'
        'De manera que si un miembro padece, todos los miembros se duelen con él, y si un miembro recibe honra, todos '
        'los miembros con él se gozan. Vosotros, pues, sois el cuerpo de Cristo, y miembros cada uno en particular.',
    'Somos un solo cuerpo en Cristo. Señor, que nadie sufra ni se alegre solo.',
  ),
  Misterio(
    'La Jerusalén celestial',
    'Apocalipsis 21:1-4.22-27',
    'Vi un cielo nuevo y una tierra nueva. El primer cielo y la primera tierra han desaparecido, el mar ya no existe. Vi '
        'la Ciudad Santa, la nueva Jerusalén, bajando del cielo, de Dios, preparada como novia que se arregla para el '
        'novio.\n\n'
        'Oí una voz potente que salía del trono: «Mira la morada de Dios entre los hombres: morará con ellos; ellos '
        'serán su pueblo y Dios mismo estará con ellos. Les enjugará las lágrimas de los ojos. Ya no habrá muerte ni '
        'pena ni llanto ni dolor. Todo lo antiguo ha pasado».\n\n'
        'No vi en ella templo alguno, porque el Señor Dios Todopoderoso y el Cordero son su templo. La ciudad no '
        'necesita que la ilumine el sol ni la luna, porque la ilumina la gloria de Dios, y su lámpara es el Cordero.\n\n'
        'A su luz caminarán las naciones, y los reyes del mundo le llevarán sus riquezas. Sus puertas no se cerrarán de '
        'día. Noche no habrá allí. Le traerán la riqueza y el fasto de las naciones. No entrará en ella nada profano, ni '
        'depravados ni mentirosos; sólo entrarán los inscritos en el libro de la vida del Cordero.',
    'Dios enjugará toda lágrima. Señor, llévanos a la casa de tu luz.',
  ),
]);

const series = [gozosos, dolorosos, gloriosos];
