// Celebraciones de la portada y del calendario
import 'package:flutter_test/flutter_test.dart';
import 'package:missale_mozarabicum/services/celebraciones.dart';

void main() {
  test('próxima celebración', () {
    ({DateTime fecha, String codigo}) tras(int a, int m, int d) => proximaCelebracion(DateTime(a, m, d, 18, 30));
    expect(tras(2026, 12, 12), (fecha: DateTime(2026, 12, 13), codigo: 'adv5'));
    expect(tras(2026, 12, 13).codigo, 'adv5'); // el mismo día, también por la tarde
    expect(tras(2026, 12, 21).codigo, 'nav1');
    expect(tras(2026, 12, 26).codigo, 'nav_esteban');
    expect(tras(2026, 12, 27).codigo, 'nav_juan');
    expect(tras(2026, 12, 28).codigo, 'nav_inocentes');
    expect(tras(2026, 12, 29), (fecha: DateTime(2027, 11, 14), codigo: 'adv1'));
  });

  test('días que faltan, sin que cuente la hora ni el cambio de hora', () {
    expect(diasHasta(DateTime(2026, 12, 12, 23, 59), DateTime(2026, 12, 13)), 1);
    expect(diasHasta(DateTime(2026, 10, 24), DateTime(2026, 10, 26)), 2);
  });

  test('solo se eligen las celebraciones cargadas', () {
    expect(codigoDeFecha(DateTime(2026, 12, 25)), 'nav1');
    expect(codigoDeFecha(DateTime(2026, 12, 24)), null);
    expect(codigoDeFecha(DateTime(2026, 11, 23)), 'san_clemente');
    // El 23 de noviembre de 2031 es domingo de Adviento: se celebra el santo
    expect(DateTime(2031, 11, 23).weekday, DateTime.sunday);
    expect(codigoDeFecha(DateTime(2031, 11, 23)), 'san_clemente');
  });
}
