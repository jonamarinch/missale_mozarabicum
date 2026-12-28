import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// El navegador guarda los datos con ese nombre
void descargarArchivo(Uint8List datos, String nombre, String tipo) {
  final url = web.URL.createObjectURL(web.Blob([datos.toJS].toJS, web.BlobPropertyBag(type: tipo)));
  final enlace = web.HTMLAnchorElement()
    ..href = url
    ..download = nombre;
  web.document.body!.append(enlace);
  enlace.click();
  enlace.remove();
  // Con margen: algunos navegadores leen los datos después del toque
  Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
}
