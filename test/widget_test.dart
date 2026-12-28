// Celebraciones de la portada y del calendario
import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';

void main() {
  test('próxima celebración', () {
    ({DateTime fecha, String codigo}) tras(int a, int m, int d) => proximaCelebracion(DateTime(a, m, d, 18, 30));
    expect(tras(2026, 12, 12), (fecha: DateTime(2026, 12, 13), codigo: 'adv5'));
    expect(tras(2026, 12, 13).codigo, 'adv5'); // el mismo día, también por la tarde
    expect(tras(2026, 12, 21).codigo, 'san_tomas');
    expect(tras(2026, 12, 22).codigo, 'nav1');
    expect(tras(2026, 12, 26).codigo, 'nav_esteban');
    expect(tras(2026, 12, 27).codigo, 'nav_juan');
    expect(tras(2026, 12, 28).codigo, 'nav_inocentes');
    expect(tras(2026, 12, 29).codigo, 'nav_santiago');
    expect(tras(2026, 12, 30), (fecha: DateTime(2027, 1, 1), codigo: 'nav2'));
    expect(tras(2027, 1, 7), (fecha: DateTime(2027, 1, 7), codigo: 'san_julian_basilisa'));
    expect(tras(2027, 1, 8), (fecha: DateTime(2027, 1, 8), codigo: 'san_luciano'));
    expect(tras(2027, 1, 9), (fecha: DateTime(2027, 1, 10), codigo: 'nav4_octava'));
    expect(tras(2027, 1, 11), (fecha: DateTime(2027, 1, 14), codigo: 'san_felix_pincis'));
    expect(tras(2027, 1, 16), (fecha: DateTime(2027, 1, 16), codigo: 'san_marcelo_papa'));
    expect(tras(2027, 1, 18), (fecha: DateTime(2027, 1, 18), codigo: 'san_prisca'));
    expect(tras(2027, 1, 19), (fecha: DateTime(2027, 1, 20), codigo: 'san_fabian_sebastian'));
    expect(tras(2027, 2, 8), (fecha: DateTime(2027, 2, 9), codigo: 'san_apolonia'));
    expect(tras(2027, 2, 10), (fecha: DateTime(2027, 2, 10), codigo: 'cua_ceniza'));
    expect(tras(2027, 2, 14).codigo, 'cua1');
    expect(tras(2027, 2, 15), (fecha: DateTime(2027, 2, 15), codigo: 'san_valentin'));
    expect(tras(2027, 2, 13), (fecha: DateTime(2027, 2, 14), codigo: 'cua1'));
  });

  test('días que faltan, sin que cuente la hora ni el cambio de hora', () {
    expect(diasHasta(DateTime(2026, 12, 12, 23, 59), DateTime(2026, 12, 13)), 1);
    expect(diasHasta(DateTime(2026, 10, 24), DateTime(2026, 10, 26)), 2);
  });

  test('solo se eligen las celebraciones cargadas', () {
    expect(codigoDeFecha(DateTime(2026, 12, 25)), 'nav1');
    expect(codigoDeFecha(DateTime(2026, 12, 18)), 'san_anunciacion');
    // El 18 de diciembre de 2033 es domingo de Adviento: la Anunciación pasa al lunes
    expect(DateTime(2033, 12, 18).weekday, DateTime.sunday);
    expect(codigoDeFecha(DateTime(2033, 12, 18)), 'adv6');
    expect(codigoDeFecha(DateTime(2033, 12, 19)), 'san_anunciacion');
    expect(codigoDeFecha(DateTime(2026, 12, 24)), null);
    expect(codigoDeFecha(DateTime(2026, 11, 23)), 'san_clemente');
    // El 23 de noviembre de 2031 es domingo de Adviento: san Clemente pasa al lunes
    expect(DateTime(2031, 11, 23).weekday, DateTime.sunday);
    expect(codigoDeFecha(DateTime(2031, 11, 23)), 'adv2');
    expect(codigoDeFecha(DateTime(2031, 11, 24)), 'san_clemente');
  });

  test('del 1 al 6 de enero', () {
    List<String?> enero(int a) => [for (var d = 1; d <= 6; d++) codigoDeFecha(DateTime(a, 1, d))];
    expect(enero(2027), ['nav2', null, 'nav3', null, 'nav_ayuno', 'nav4']); // domingo 3
    expect(enero(2030), ['nav2', null, null, null, 'nav_ayuno', 'nav4']); // el 6 es domingo
    expect(enero(2034), ['nav2', 'nav3', null, null, 'nav_ayuno', 'nav4']); // el 1 es domingo
    expect(enero(2031), ['nav2', null, null, 'nav_ayuno', 'nav3', 'nav4']); // el 5 es domingo
  });
}
