import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../modules/sqlite_quiz/core/app_theme.dart';
import 'auth_service.dart';
import 'home_menu_screen.dart';
import 'login_screen.dart';
import 'uas_theme.dart';

class UasApp extends StatelessWidget {
  const UasApp({super.key, this.startupError});

  /// Pesan error jika Firebase gagal diinisialisasi.
  final String? startupError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UAS PBO',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Tema login & menu utama dibatasi di sini; modul lain memakai tema masing-masing.
      home: Theme(
        data: UasTheme.data,
        child: startupError != null
            ? LoginScreen(startupError: startupError)
            : StreamBuilder<User?>(
                stream: AuthService().authStateChanges,
                builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(body: Center(child: CircularProgressIndicator()));
                  }
                  if (snapshot.hasData) {
                    return const HomeMenuScreen();
                  }
                  return const LoginScreen();
                },
              ),
      ),
    );
  }
}
