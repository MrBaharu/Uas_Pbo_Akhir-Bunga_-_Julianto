import 'package:flutter/material.dart';

/// Tombol panah kembali di sudut kiri atas AppBar setiap modul.
/// Menutup halaman modul dan kembali ke Menu Utama.
class ModuleBackButton extends StatelessWidget {
  const ModuleBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded),
      tooltip: 'Kembali ke menu utama',
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}
