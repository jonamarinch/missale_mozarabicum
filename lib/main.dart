// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:missale_mozarabicum/models/app_settings.dart';
import 'package:missale_mozarabicum/config/tema.dart';
import 'package:missale_mozarabicum/screens/portada_screen.dart';
import 'package:missale_mozarabicum/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configuración de Firebase para Android, iOS y web (lib/firebase_options.dart, generado y fuera de Git)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);


  // Inicializar formatos de fecha para todos los idiomas que usas
  await Future.wait([
    initializeDateFormatting('es_ES'),
    initializeDateFormatting('en_US'),
    initializeDateFormatting('es'),
    initializeDateFormatting('en'),
  ]);

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.value ?? const AppSettings();

    return MaterialApp(
      title: 'Missale Mozarabicum',
      locale: settings.locale,
      themeMode: settings.themeMode,

      // Tema claro
      theme: construirTema(
        brightness: Brightness.light,
        useSystemFont: settings.useSystemFont,
      ),

      // Tema oscuro
      darkTheme: construirTema(
        brightness: Brightness.dark,
        useSystemFont: settings.useSystemFont,
      ),

      home: const PortadaScreen(),
    );
  }
}
