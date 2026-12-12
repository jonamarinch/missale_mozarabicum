import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:missale_mozarabicum/services/estilos_factory.dart';

// Método auxiliar para aplicar fuente según configuración (fuera de la clase)
TextStyle? _getTextStyle(TextStyle? baseStyle, {required bool useSystemFont}) {
  if (baseStyle == null) return null;
  return useSystemFont ? baseStyle : GoogleFonts.cardo(textStyle: baseStyle);
}

/// Tema de la app, en claro y en oscuro. Lo usan la web pública y la de administración.
ThemeData construirTema({
  required Brightness brightness,
  required bool useSystemFont,
}) {
  final isDark = brightness == Brightness.dark;

  // Colores base
  final primaryColor = const Color(0xFFB8AAA1);
  final backgroundColor = isDark ? const Color(0xFF121212) : const Color(0xFFFFFBF7);
  final surfaceColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
  final onSurfaceColor = isDark ? Colors.white : Colors.black87;

  // Esquema de colores
  final colorScheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: brightness,
    surface: surfaceColor,
    onSurface: onSurfaceColor,
  );

  // TextTheme base
  TextTheme textTheme;
  if (useSystemFont) {
    textTheme = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
  } else {
    final baseTheme = brightness == Brightness.dark
        ? ThemeData.dark()
        : ThemeData.light();
    textTheme = GoogleFonts.cardoTextTheme(baseTheme.textTheme);
  }

  // Aplicar colores al textTheme
  textTheme = textTheme.apply(
    bodyColor: onSurfaceColor,
    displayColor: onSurfaceColor,
  );

  final theme = ThemeData(
    colorScheme: colorScheme,
    brightness: brightness,
    textTheme: textTheme,
    scaffoldBackgroundColor: backgroundColor,

    // AppBar personalizado
    appBarTheme: AppBarTheme(
      backgroundColor: surfaceColor,
      foregroundColor: onSurfaceColor,
      elevation: 0,
      titleTextStyle: _getTextStyle(
        textTheme.titleLarge,
        useSystemFont: useSystemFont,
      )?.copyWith(
        color: onSurfaceColor,
        fontWeight: FontWeight.w600,
      ),
    ),

    // Botones elevados
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        textStyle: _getTextStyle(
          textTheme.labelLarge,
          useSystemFont: useSystemFont,
        ),
      ),
    ),

    // Botones de texto
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: _getTextStyle(
          textTheme.labelLarge,
          useSystemFont: useSystemFont,
        ),
      ),
    ),

    // Diálogos
    dialogTheme: DialogThemeData(
      backgroundColor: surfaceColor,
      titleTextStyle: _getTextStyle(
        textTheme.headlineSmall,
        useSystemFont: useSystemFont,
      )?.copyWith(color: onSurfaceColor),
      contentTextStyle: _getTextStyle(
        textTheme.bodyMedium,
        useSystemFont: useSystemFont,
      )?.copyWith(color: onSurfaceColor),
    ),

    // Input decorations
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderSide: BorderSide(color: onSurfaceColor.withOpacity(0.3)),
      ),
    ),
  );

  // Añadir los estilos personalizados de la app
  return theme.copyWith(
    extensions: [
      buildAppTextStyles(textTheme, isDarkMode: isDark),
    ],
  );
}
