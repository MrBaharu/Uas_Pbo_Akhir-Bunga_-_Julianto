import 'package:flutter/material.dart';

/// Tema sederhana untuk halaman login dan menu utama.
class UasTheme {
  UasTheme._();

  static const Color ink = Color(0xFF1F2933);
  static const Color navy = Color(0xFF1E3A5F);
  static const Color paper = Color(0xFFF6F4F0);
  static const Color line = Color(0xFFE2DED6);
  static const Color muted = Color(0xFF6B7280);
  static const Color danger = Color(0xFFB3261E);

  static ThemeData get data {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.light,
    ).copyWith(primary: navy, surface: Colors.white);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
    );
  }

  static InputDecoration input(String label, IconData icon, {Widget? suffix}) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(line),
      enabledBorder: border(line),
      focusedBorder: border(navy, 1.5),
      errorBorder: border(danger),
      focusedErrorBorder: border(danger, 1.5),
    );
  }
}
