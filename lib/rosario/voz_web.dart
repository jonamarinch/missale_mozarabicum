// Reproduce las grabaciones del rosario en el navegador
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/services.dart' show rootBundle;
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';
import 'package:missale_mozarabicum/rosario/voz.dart';
import 'package:web/web.dart' as web;

Locutor crearLocutor() => _Grabaciones();

class _Grabaciones implements Locutor {
  // Siempre el mismo reproductor: el iPhone solo deja sonar al que se activó con un toque
  final web.HTMLAudioElement _audio = web.HTMLAudioElement();
  final web.HTMLAudioElement _siguiente = web.HTMLAudioElement()..preload = 'auto';
  Map<String, String>? _indice;
  Completer<bool>? _fin;

  /// Un instante de silencio, para activar el reproductor en el mismo toque
  static const _silencio = 'data:audio/wav;base64,UklGRiQAAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQAAAAA=';

  String? _ruta(String texto, Voz voz) {
    final archivo = _indice?[claveDeAudio(texto, voz)];
    return archivo == null ? null : 'assets/assets/rosario/$archivo';
  }

  @override
  Future<bool> preparar() async {
    try {
      _audio.src = _silencio;
      // El silencio puede cortarse al poner la primera grabación: no importa
      unawaited(_audio.play().toDart.then((_) {}, onError: (_) {}));
      _indice ??=
          Map<String, String>.from(jsonDecode(await rootBundle.loadString('assets/rosario/indice.json')) as Map);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> decir(String texto, Voz voz) async {
    final ruta = _ruta(texto, voz);
    if (ruta == null) return false;
    final fin = Completer<bool>();
    _fin = fin;
    void acabar(bool bien) {
      if (!fin.isCompleted) fin.complete(bien);
    }

    _audio
      ..onended = ((web.Event _) => acabar(true)).toJS
      ..onerror = ((web.Event _) => acabar(false)).toJS
      ..src = ruta;
    try {
      await _audio.play().toDart;
    } catch (_) {
      // También pasa al cambiar de cuenta mientras cargaba
      acabar(false);
    }
    return fin.future;
  }

  @override
  void adelantar(String texto, Voz voz) {
    final ruta = _ruta(texto, voz);
    if (ruta != null && !_siguiente.src.endsWith(ruta)) _siguiente.src = ruta;
  }

  @override
  void callar() {
    final fin = _fin;
    _audio.pause();
    if (fin != null && !fin.isCompleted) fin.complete(false);
  }
}
