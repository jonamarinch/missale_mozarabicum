// Web de administración, https://missalemozarabicum-admin.web.app (petición del usuario, 12/12/2026):
// registro dominical y Misas en PDF, con clave. Se construye aparte con `-t lib/main_admin.dart`,
// así la web pública no lleva nada de esto.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:missale_mozarabicum/config/tema.dart';
import 'package:missale_mozarabicum/firebase_options.dart';
import 'package:missale_mozarabicum/screens/admin_acceso.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Future.wait([initializeDateFormatting('es_ES'), initializeDateFormatting('es')]);
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Administración · Missale Mozarabicum',
        navigatorKey: navegadorAdmin,
        theme: construirTema(brightness: Brightness.light, useSystemFont: false),
        darkTheme: construirTema(brightness: Brightness.dark, useSystemFont: false),
        builder: (context, child) => CierrePorInactividad(child: child!),
        home: const AdminAcceso(),
      );
}
