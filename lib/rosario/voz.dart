// El rosario en audio: lo lee la voz del navegador (a prueba, petición del usuario, 12/12/2026).
// Fuera de la web no hay voz.
import 'package:missale_mozarabicum/rosario/pasos_rosario.dart';
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';

export 'voz_ninguna.dart' if (dart.library.js_interop) 'voz_web.dart' show crearLocutor;

/// Quien lee en voz alta, con una voz para C y otra para P
abstract interface class Locutor {
  /// Busca las voces en español; false si no hay ninguna. Hay que llamarlo al tocar un botón.
  Future<bool> preparar();

  /// Lee un texto y termina cuando acaba de leerlo; false si se ha callado antes
  Future<bool> decir(String texto, Voz voz);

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

/// Frases cortas: algunos navegadores se callan a mitad de un texto largo
List<String> enFrases(String texto, {int maximo = 180}) {
  final frases = <String>[];
  for (final parte in comoSeLee(texto).split(RegExp(r'(?<=[.;:?!])\s+'))) {
    if (frases.isNotEmpty && frases.last.length + parte.length < maximo) {
      frases.last = '${frases.last} $parte';
      continue;
    }
    // Una sola frase muy larga se parte en las comas
    var resto = parte;
    while (resto.length > maximo) {
      final corte = resto.lastIndexOf(', ', maximo);
      if (corte < 40) break;
      frases.add(resto.substring(0, corte + 1));
      resto = resto.substring(corte + 2);
    }
    if (resto.isNotEmpty) frases.add(resto);
  }
  return frases;
}
