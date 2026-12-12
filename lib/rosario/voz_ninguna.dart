import 'package:missale_mozarabicum/rosario/textos_rosario.dart';
import 'package:missale_mozarabicum/rosario/voz.dart';

Locutor crearLocutor() => _Mudo();

class _Mudo implements Locutor {
  @override
  Future<bool> preparar() async => false;

  @override
  Future<bool> decir(String texto, Voz voz) async => false;

  @override
  void adelantar(String texto, Voz voz) {}

  @override
  void callar() {}
}
