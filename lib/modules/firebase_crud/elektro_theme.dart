import 'package:flutter/material.dart';

/// Tema (amber) khusus modul Firebase CRUD.
class ElektroTheme {
  ElektroTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.amber,
        brightness: Brightness.light,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static InputDecoration input(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.7),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'Warning':
        return Colors.orange;
      case 'Error':
        return Colors.red;
      default:
        return Colors.green;
    }
  }
}
