import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/screens/admin_acceso.dart';
import 'package:missale_mozarabicum/screens/exportar_pdf_screen.dart';
import 'package:missale_mozarabicum/screens/registro_screen.dart';

/// Inicio de la administración
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget opcion(IconData icono, String titulo, String detalle, Widget pantalla) => Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            leading: Icon(icono, size: 32, color: const Color(0xFFA32A2A)),
            title: Text(titulo, style: const TextStyle(fontFamily: 'Cardo', fontSize: 20, fontWeight: FontWeight.w700)),
            subtitle: Text(detalle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla)),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administración'),
        actions: [
          IconButton(onPressed: cerrarSesionAdmin, icon: const Icon(Icons.logout), tooltip: 'Salir'),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              opcion(Icons.bar_chart, 'Registro dominical', 'Asistentes, comulgantes, fondos recibidos y gastos',
                  const RegistroScreen()),
              opcion(Icons.picture_as_pdf_outlined, 'Misas en PDF', 'Descargar o imprimir la liturgia de cada día',
                  const ExportarPdfScreen()),
              const SizedBox(height: 8),
              Text(
                'La sesión se cierra al cerrar esta página o tras ${tiempoSinUso.inMinutes} minutos sin uso.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).hintColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
