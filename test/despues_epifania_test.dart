import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';

void main() {
  test('Pascua', () {
    expect(pascuaDe(2026), DateTime(2026, 4, 5));
    expect(pascuaDe(2027), DateTime(2027, 3, 28));
    expect(pascuaDe(2038), DateTime(2038, 4, 25));
  });

  test('Domingos después de la octava de Epifanía', () {
    // 2027: Pascua 28 de marzo, Ceniza 10 de febrero; domingo antes de Ceniza, 7 de febrero
    expect(codigoDeFecha(DateTime(2027, 1, 17)), 'dep1');
    expect(codigoDeFecha(DateTime(2027, 1, 24)), 'dep2');
    expect(codigoDeFecha(DateTime(2027, 1, 31)), 'dep3');
    expect(codigoDeFecha(DateTime(2027, 2, 7)), 'dep9');
    expect(codigoDeFecha(DateTime(2027, 1, 10)), isNull);
    // 2038: Pascua 25 de abril; siete domingos y el de antes de Ceniza (7 de marzo)
    expect(codigoDeFecha(DateTime(2038, 1, 17)), 'dep1');
    expect(codigoDeFecha(DateTime(2038, 2, 28)), 'dep7');
    expect(codigoDeFecha(DateTime(2038, 3, 7)), 'dep9');
  });

  test('Domingos de Cuaresma', () {
    // 2027: Pascua 28 de marzo
    expect(codigoDeFecha(DateTime(2027, 2, 14)), 'cua1');
    expect(codigoDeFecha(DateTime(2027, 3, 14)), 'cua5');
    expect(codigoDeFecha(DateTime(2027, 3, 21)), isNull);
    expect(colorDeCodigo('cua3'), colorAdviento);
  });

  test('Domingos de Pascua', () {
    // 2027: Pascua 28 de marzo
    expect(codigoDeFecha(DateTime(2027, 3, 28)), 'pas1');
    expect(codigoDeFecha(DateTime(2027, 4, 4)), 'pas2');
    expect(codigoDeFecha(DateTime(2027, 5, 2)), 'pas6');
    expect(colorDeCodigo('pas3'), colorBlanco);
    expect(codigoDeFecha(DateTime(2027, 5, 6)), 'pas7'); // Ascensión, jueves
    expect(codigoDeFecha(DateTime(2027, 5, 9)), 'pas8');
    expect(codigoDeFecha(DateTime(2027, 5, 16)), 'pen1');
    expect(colorDeCodigo('pen1'), colorMartires);
  });

  test('Domingos después de Pentecostés y Corpus Christi (2027: Pentecostés el 16 de mayo)', () {
    expect(codigoDeFecha(DateTime(2027, 5, 23)), 'dpe1');
    expect(codigoDeFecha(DateTime(2027, 5, 27)), 'dpe_cc'); // jueves
    expect(codigoDeFecha(DateTime(2027, 5, 30)), 'dpe2');
    expect(codigoDeFecha(DateTime(2027, 7, 4)), 'dpe7');
    expect(codigoDeFecha(DateTime(2027, 7, 11)), isNull);
    expect(colorDeCodigo('dpe3'), colorOrdinario);
    expect(colorDeCodigo('dpe_cc'), colorBlanco);
  });

  test('Santos de Adviento y Navidad del Missale mixtum', () {
    expect(codigoDeFecha(DateTime(2027, 11, 29)), 'san_saturnino'); // lunes
    expect(codigoDeFecha(DateTime(2027, 11, 30)), 'san_andres');
    expect(codigoDeFecha(DateTime(2027, 12, 10)), 'san_eulalia');
    expect(codigoDeFecha(DateTime(2027, 12, 21)), 'san_tomas');
    expect(codigoDeFecha(DateTime(2027, 12, 29)), 'nav_santiago');
    // En 2026 el 29 de noviembre es domingo de Adviento: San Saturnino pasa al 1 de diciembre (el 30 es San Andrés)
    expect(codigoDeFecha(DateTime(2026, 11, 30)), 'san_andres');
    expect(codigoDeFecha(DateTime(2026, 12, 1)), 'san_saturnino');
    expect(colorDeCodigo('san_tomas'), colorMartires);
  });

  test('Grandes santos del año', () {
    expect(codigoDeFecha(DateTime(2027, 6, 24)), 'san_juan_bautista');
    expect(codigoDeFecha(DateTime(2027, 8, 15)), 'san_asuncion');
    expect(codigoDeFecha(DateTime(2027, 11, 1)), 'san_todos_santos');
    // En 2025 el 29 de junio es domingo (3.º después de Pentecostés): se celebra el santo
    expect(codigoDeFecha(DateTime(2025, 6, 29)), 'san_pedro_pablo');
    // En 2038 el Corpus cae el 24 de junio: San Juan Bautista pasa al 25
    expect(codigoDeFecha(DateTime(2038, 6, 24)), 'dpe_cc');
    expect(codigoDeFecha(DateTime(2038, 6, 25)), 'san_juan_bautista');
    expect(colorDeCodigo('san_pedro_pablo'), colorMartires);
    expect(colorDeCodigo('san_asuncion'), colorBlanco);
  });
}
