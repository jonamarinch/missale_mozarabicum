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
    // El 17 de enero es San Antonio abad: el santo manda sobre el domingo corriente
    expect(codigoDeFecha(DateTime(2027, 1, 17)), 'san_antonio_abad');
    // El 24 es San Babilés: el santo manda sobre el domingo
    expect(codigoDeFecha(DateTime(2027, 1, 24)), 'san_babiles');
    expect(codigoDeFecha(DateTime(2027, 1, 31)), 'san_ciro_juan'); // santo en domingo corriente
    expect(codigoDeFecha(DateTime(2027, 2, 7)), 'dep9');
    // El domingo dentro de la octava repite la Epifanía, si no hay santo (26/12/2026)
    expect(codigoDeFecha(DateTime(2027, 1, 10)), 'nav4_octava');
    expect(colorDeCodigo('nav4_octava'), colorBlanco);
    expect(codigoDeFecha(DateTime(2029, 1, 7)), 'san_julian_basilisa');
    // 2038: Pascua 25 de abril; siete domingos y el de antes de Ceniza (7 de marzo)
    expect(codigoDeFecha(DateTime(2038, 1, 17)), 'san_antonio_abad');
    expect(codigoDeFecha(DateTime(2038, 2, 28)), 'dep7');
    expect(codigoDeFecha(DateTime(2038, 3, 7)), 'dep9');
  });

  test('Domingos de Cuaresma', () {
    // 2027: Pascua 28 de marzo
    expect(codigoDeFecha(DateTime(2027, 2, 14)), 'cua1');
    expect(codigoDeFecha(DateTime(2027, 3, 14)), 'cua5');
    expect(codigoDeFecha(DateTime(2027, 3, 21)), 'cua_ramos');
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
    // Después del séptimo se repiten del segundo al séptimo (Breviario de 1502, fol. 256r)
    expect(codigoDeFecha(DateTime(2027, 7, 11)), 'dpe2_rep');
    expect(colorDeCodigo('dpe2_rep'), colorOrdinario);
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

  test('Santos de febrero, mayo y septiembre', () {
    expect(codigoDeFecha(DateTime(2027, 2, 2)), 'san_purificacion');
    expect(codigoDeFecha(DateTime(2027, 2, 22)), 'san_catedra_pedro');
    expect(codigoDeFecha(DateTime(2027, 5, 3)), 'san_cruz_mayo');
    expect(codigoDeFecha(DateTime(2027, 8, 10)), 'san_lorenzo');
    expect(codigoDeFecha(DateTime(2027, 9, 8)), 'san_natividad_virgen');
    expect(codigoDeFecha(DateTime(2027, 9, 29)), 'san_miguel');
    // En 2026 el 22 de febrero es el 1.er domingo de Cuaresma: la Cátedra pasa al lunes
    expect(codigoDeFecha(DateTime(2026, 2, 22)), 'cua1');
    expect(codigoDeFecha(DateTime(2026, 2, 23)), 'san_catedra_pedro');
    // En 2026 el 3 de mayo es el 5.º domingo de Pascua: la Invención de la Cruz pasa al lunes
    expect(codigoDeFecha(DateTime(2026, 5, 3)), 'pas5');
    expect(codigoDeFecha(DateTime(2026, 5, 4)), 'san_cruz_mayo');
    expect(colorDeCodigo('san_lorenzo'), colorMartires);
    expect(colorDeCodigo('san_miguel'), colorBlanco);
  });

  test('Apóstoles', () {
    expect(codigoDeFecha(DateTime(2026, 2, 24)), 'san_matias');
    // 2027: miércoles de Cuaresma; en las ferias del misal no se celebra el santo
    expect(codigoDeFecha(DateTime(2027, 2, 24)), 'cua2_mie');
    expect(codigoDeFecha(DateTime(2027, 8, 24)), 'san_bartolome');
    expect(codigoDeFecha(DateTime(2027, 9, 21)), 'san_mateo');
    expect(codigoDeFecha(DateTime(2027, 10, 28)), 'san_simon_judas');
    expect(colorDeCodigo('san_mateo'), colorMartires);
  });

  test('Santas de julio y noviembre y Degollación del Bautista', () {
    expect(codigoDeFecha(DateTime(2027, 7, 19)), 'san_justa_rufina');
    expect(codigoDeFecha(DateTime(2027, 7, 22)), 'san_magdalena');
    expect(codigoDeFecha(DateTime(2027, 8, 29)), 'san_degollacion');
    expect(colorDeCodigo('san_magdalena'), colorBlanco);
    expect(colorDeCodigo('san_cecilia'), colorMartires);
    // 2026: el 22 de noviembre es domingo de Adviento; el 23 es San Clemente, así que Santa Cecilia pasa al 24
    expect(codigoDeFecha(DateTime(2026, 11, 23)), 'san_clemente');
    expect(codigoDeFecha(DateTime(2026, 11, 24)), 'san_cecilia');
  });

  test('San Vicente, Santa Águeda y Exaltación de la Cruz', () {
    expect(codigoDeFecha(DateTime(2027, 1, 22)), 'san_vicente');
    expect(codigoDeFecha(DateTime(2027, 2, 5)), 'san_agueda');
    expect(codigoDeFecha(DateTime(2027, 9, 14)), 'san_exaltacion_cruz');
    expect(colorDeCodigo('san_vicente'), colorMartires);
  });

  test('San Julián y Santa Basilisa, Santa Inés y Santos Cosme y Damián', () {
    expect(codigoDeFecha(DateTime(2027, 1, 7)), 'san_julian_basilisa');
    expect(codigoDeFecha(DateTime(2027, 1, 21)), 'san_ines');
    expect(codigoDeFecha(DateTime(2027, 9, 27)), 'san_cosme_damian');
    expect(colorDeCodigo('san_ines'), colorMartires);
  });

  test('San Martín', () {
    expect(codigoDeFecha(DateTime(2027, 11, 11)), 'san_martin');
  });

  test('Justo y Pastor, Servando y Germán, Acisclo y Victoria', () {
    expect(codigoDeFecha(DateTime(2027, 8, 6)), 'san_justo_pastor');
    expect(codigoDeFecha(DateTime(2027, 10, 23)), 'san_servando_german');
    expect(codigoDeFecha(DateTime(2027, 11, 17)), 'san_acisclo');
    expect(colorDeCodigo('san_acisclo'), colorMartires);
  });

  test('Santa Cristina, Fausto, Januario y Marcial, San Román', () {
    expect(codigoDeFecha(DateTime(2027, 7, 24)), 'san_cristina');
    expect(codigoDeFecha(DateTime(2027, 9, 28)), 'san_fausto');
    expect(codigoDeFecha(DateTime(2027, 11, 18)), 'san_roman');
    expect(codigoDeFecha(DateTime(2027, 11, 16)), 'san_sperato');
    expect(codigoDeFecha(DateTime(2027, 8, 25)), 'san_genesio');
    expect(codigoDeFecha(DateTime(2027, 1, 24)), 'san_babiles');
    expect(codigoDeFecha(DateTime(2027, 1, 28)), 'san_tirso');
    expect(codigoDeFecha(DateTime(2027, 2, 16)), 'san_fructuoso');
    expect(codigoDeFecha(DateTime(2026, 3, 3)), 'san_emeterio_celedonio');
    expect(codigoDeFecha(DateTime(2026, 5, 15)), 'san_torcuato');
    expect(codigoDeFecha(DateTime(2027, 6, 17)), 'san_adrian_natalia');
    expect(codigoDeFecha(DateTime(2027, 7, 12)), 'san_marciana');
    expect(codigoDeFecha(DateTime(2027, 7, 29)), 'san_felix');
    expect(codigoDeFecha(DateTime(2027, 1, 8)), 'san_luciano');
    expect(codigoDeFecha(DateTime(2027, 2, 12)), 'san_eulalia_barcelona');
    expect(codigoDeFecha(DateTime(2027, 1, 20)), 'san_fabian_sebastian');
    expect(codigoDeFecha(DateTime(2027, 7, 27)), 'san_cristobal');
    expect(codigoDeFecha(DateTime(2026, 3, 19)), 'san_jose');
    expect(codigoDeFecha(DateTime(2028, 4, 4)), 'san_isidoro');
    expect(codigoDeFecha(DateTime(2027, 9, 22)), 'san_mauricio');
    expect(colorDeCodigo('san_mauricio'), colorDeCodigo('san_cristobal'));
    expect(colorDeCodigo('san_roman'), colorMartires);
  });
}
