// El rosario en audio: grabaciones hechas de antemano con una voz neuronal (tool/grabar_rosario.py),
// iguales en todos los dispositivos. Fuera de la web no hay audio.
import 'package:missale_mozarabicum/rosario/pasos_rosario.dart';
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';

export 'voz_ninguna.dart' if (dart.library.js_interop) 'voz_web.dart' show crearLocutor;

/// Quien lee en voz alta, con una voz para C y otra para P
abstract interface class Locutor {
  /// Carga el índice de las grabaciones; false si no se puede. Hay que llamarlo al tocar un botón.
  Future<bool> preparar();

  /// Lee un texto y termina cuando acaba de leerlo; false si se ha callado antes
  Future<bool> decir(String texto, Voz voz);

  /// Va cargando lo que viene después, para que no haya esperas
  void adelantar(String texto, Voz voz);

  void callar();
}

/// Trozos en que se lee un paso, en el mismo orden en que se ven. En las lecturas, el primero es el título.
List<Linea> trozosDe(Paso paso) {
  List<Linea> parrafos(Voz voz, String texto) => [for (final p in texto.split('\n\n')) (voz: voz, texto: p)];
  final lectura = paso.lectura, letania = paso.letania;
  if (lectura != null) {
    return [(voz: Voz.c, texto: '${paso.parte}: ${lectura.titulo}.'), ...parrafos(Voz.c, lectura.lectura)];
  }
  if (letania != null) {
    return [
      for (final (c, p) in letania) ...[(voz: Voz.c, texto: c), (voz: Voz.p, texto: p)],
    ];
  }
  return [for (final l in paso.lineas) ...parrafos(l.voz, l.texto)];
}

/// El texto como se dice: sin las cruces ni los signos que no se leen
String comoSeLee(String texto) => texto
    .replaceAll('(✠)', '')
    .replaceAll('✠', '')
    .replaceAll('pecador/a', 'pecador')
    .replaceAll(RegExp('[«»“”]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(' ,', ',')
    .trim();

/// Clave de una grabación en assets/rosario/indice.json: quién la dice y lo que dice
String claveDeAudio(String texto, Voz voz) => '${voz.name}|${comoSeLee(texto)}';
