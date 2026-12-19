import 'package:flutter/material.dart';

class TemaUniTask {
  static const Color verdeAgua = Color(0xFF009688);
  static const Color verdeOscuro = Color(0xFF065F56);
  static const Color menta = Color(0xFFD5F5EE);
  static const Color fondo = Color(0xFFF0FFFB);

  static ThemeData get claro {
    return ThemeData(
      useMaterial3: true,

      colorScheme: ColorScheme.fromSeed(
        seedColor: verdeAgua,
        brightness: Brightness.light,
      ),

      scaffoldBackgroundColor: fondo,

      appBarTheme: const AppBarTheme(
        backgroundColor: menta,
        foregroundColor: verdeOscuro,
        centerTitle: true,
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: verdeAgua,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}