// Voz del navegador (Web Speech API): gratuita, sin enviar nada a ningún servicio nuestro
import 'dart:async';
import 'dart:js_interop';

import 'package:missale_mozarabicum/rosario/textos_rosario.dart';
import 'package:missale_mozarabicum/rosario/voz.dart';
import 'package:web/web.dart' as web;

Locutor crearLocutor() => _Navegador();

class _Navegador implements Locutor {
  web.SpeechSynthesis get _habla => web.window.speechSynthesis;

  web.SpeechSynthesisVoice? _c, _p;

  /// Se guarda la frase que se está leyendo: si no, algún navegador la pierde y no avisa al terminar
  web.SpeechSynthesisUtterance? _frase;
  Completer<bool>? _fin;

  /// Las mejores primero: de España, y entre ellas las que suenan naturales
  static int _puntos(web.SpeechSynthesisVoice v) {
    final nombre = v.name.toLowerCase();
    return (v.lang.toLowerCase().replaceAll('_', '-') == 'es-es' ? 10 : 0) +
        (nombre.contains('natural') || nombre.contains('neural') ? 6 : 0) +
        (nombre.contains('premium') || nombre.contains('enhanced') || nombre.contains('mejorada') ? 5 : 0) +
        (nombre.contains('google') ? 3 : 0);
  }

  /// El navegador no dice si la voz es de hombre: se reconoce por los nombres habituales
  static bool _deHombre(web.SpeechSynthesisVoice v) =>
      RegExp(r'pablo|alvaro|álvaro|jorge|enrique|diego|carlos|arnau|darío|dario|male\b', caseSensitive: false)
          .hasMatch(v.name) &&
      !v.name.toLowerCase().contains('female');

  void _elegir() {
    final voces = _habla.getVoices().toDart.where((v) => v.lang.toLowerCase().startsWith('es')).toList()
      ..sort((a, b) => _puntos(b) - _puntos(a));
    if (voces.isEmpty) return;
    // Dirige una voz de hombre y responde una de mujer, si hay de las dos entre las mejores
    final mejores = voces.where((v) => v.lang == voces.first.lang && _puntos(v) == _puntos(voces.first)).toList();
    _c = mejores.where(_deHombre).firstOrNull ?? voces.first;
    final otras = voces.where((v) => v.lang == _c!.lang && v.name != _c!.name);
    // Si no hay otra voz del mismo país, la misma en otro tono
    _p = otras.where((v) => !_deHombre(v)).firstOrNull ?? otras.firstOrNull ?? _c;
  }

  @override
  Future<bool> preparar() async {
    try {
      // En el iPhone la voz solo se activa si se habla en el mismo momento del toque
      _habla.cancel();
      _habla.speak(web.SpeechSynthesisUtterance(' ')..volume = 0);
      _elegir();
      for (var i = 0; i < 25 && _c == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        _elegir();
      }
      return _c != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> decir(String texto, Voz voz) async {
    for (final frase in enFrases(texto)) {
      if (!await _decirFrase(frase, voz)) return false;
    }
    return true;
  }

  Future<bool> _decirFrase(String texto, Voz voz) {
    final fin = Completer<bool>();
    _fin = fin;
    void acabar(bool bien) {
      if (!fin.isCompleted) fin.complete(bien);
    }

    final quien = voz == Voz.c ? _c : _p;
    final frase = web.SpeechSynthesisUtterance(texto)
      ..voice = quien
      ..lang = quien?.lang ?? 'es-ES'
      ..rate = 0.9
      ..pitch = voz == Voz.p && _p == _c ? 0.75 : 1
      ..onend = ((web.Event _) => acabar(true)).toJS
      ..onerror = ((web.Event _) => acabar(true)).toJS;
    _frase = frase;
    _habla.speak(frase);
    // Por si el navegador no avisa al terminar: se sigue pasado un tiempo de sobra
    final tope = Timer(Duration(milliseconds: 6000 + texto.length * 160), () => acabar(true));
    return fin.future.whenComplete(tope.cancel);
  }

  @override
  void callar() {
    final fin = _fin;
    if (fin != null && !fin.isCompleted) fin.complete(false);
    _frase?.onend = null;
    _frase = null;
    try {
      _habla.cancel();
    } catch (_) {}
  }
}
