// Web de administración, https://missalemozarabicum-admin.web.app (petición del usuario, 12/12/2026):
// la misma portada que la web pública, con dos tarjetas más. Solo el registro pide la clave.
// Se construye aparte con `-t lib/main_admin.dart`, así la web pública no lleva nada de esto.
import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/main.dart';
import 'package:missale_mozarabicum/screens/admin_acceso.dart';
import 'package:missale_mozarabicum/screens/exportar_pdf_screen.dart';
import 'package:missale_mozarabicum/screens/portada_screen.dart';

void main() => iniciar(const PortadaScreen(adicionales: [
      (
        icono: Icons.bar_chart,
        titulo: 'Registro dominical',
        detalle: 'Asistentes, comulgantes y fondos. Con clave',
        pantalla: AdminAcceso(),
      ),
      (
        icono: Icons.description_outlined,
        titulo: 'Misas en PDF o Word',
        detalle: 'Descargar o imprimir',
        pantalla: ExportarPdfScreen(),
      ),
    ]));
