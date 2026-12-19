import 'dart:convert';

import 'package:flutter/services.dart';

/// Ficha y textos de una fiesta tal como están en Firestore, guardados dentro de la web
/// (assets/textos/, los crea `node src/fase5_subir.js --exportar-web` en el importador).
///
/// Así abrir una misa no gasta lecturas de Firestore: el plan gratuito permite 50.000 al día y cada
/// misa son más de 500, de modo que un domingo con mucha gente dejaba de cargar (12/12/2026).
/// Desde el 19/12/2026 son la reserva: la misa se lee de Firestore (con copia en el navegador) y estos solo
/// se usan si no hay conexión ni copia. Null si la fiesta no está.
Future<({Map<String, dynamic> ficha, List<Map<String, dynamic>> textos})?> fiestaIncluida(String codigo) async {
  final String json;
  try {
    json = await rootBundle.loadString('assets/textos/$codigo.json', cache: false);
  } catch (_) {
    return null;
  }
  final datos = jsonDecode(json) as Map<String, dynamic>;
  return (
    ficha: datos['ficha'] as Map<String, dynamic>,
    textos: (datos['textos'] as List).cast<Map<String, dynamic>>(),
  );
}
