// Escribe en JSON todo lo que hay que grabar del rosario (lo usa tool/grabar_rosario.py).
// Uso: dart run tool/textos_del_rosario.dart
import 'dart:convert';
import 'dart:io';

import 'package:missale_mozarabicum/rosario/pasos_rosario.dart';
import 'package:missale_mozarabicum/rosario/textos_rosario.dart';
import 'package:missale_mozarabicum/rosario/voz.dart';

void main() {
  final claves = {
    for (final s in series)
      for (final p in pasosDe(s))
        for (final t in trozosDe(p)) claveDeAudio(t.texto, t.voz),
  };
  stdout.add(utf8.encode(jsonEncode(claves.toList())));
}
