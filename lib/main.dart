import 'package:cloud_firestore/cloud_firestore.dart';
// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:missale_mozarabicum/models/app_settings.dart';
import 'package:missale_mozarabicum/config/tema.dart';
import 'package:missale_mozarabicum/screens/portada_screen.dart';
import 'package:missale_mozarabicum/firebase_options.dart';

void main() => iniciar(const PortadaScreen());

/// Arranca la app con la pantalla inicial indicada. La usa también la web de administración (main_admin.dart).
Future<void> iniciar(Widget inicio) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configuración de Firebase para Android, iOS y web (lib/firebase_options.dart, generado y fuera de Git)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Copia de los textos en el navegador, compartida entre pestañas (lib/services/textos_misa.dart)
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    webPersistentTabManager: WebPersistentMultipleTabManager(),
  );


  // Inicializar formatos de fecha para todos los idiomas que usas
  await Future.wait([
    initializeDateFormatting('es_ES'),
    initializeDateFormatting('en_US'),
    initializeDateFormatting('es'),
    initializeDateFormatting('en'),
  ]);

  runApp(ProviderScope(child: MyApp(inicio: inicio)));
}

class MyApp extends ConsumerWidget {
  final Widget inicio;

  const MyApp({super.key, required this.inicio});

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

      home: inicio,
    );
  }
}
