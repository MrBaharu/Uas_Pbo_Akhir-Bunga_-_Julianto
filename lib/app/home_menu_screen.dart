import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../modules/computer_vision/cv_module.dart';
import '../modules/firebase_crud/elektro_module.dart';
import '../modules/sqlite_quiz/quiz_module.dart';
import 'auth_service.dart';
import 'uas_theme.dart';

/// Halaman utama: 3 menu (Computer Vision, Firebase CRUD, SQLite).
class HomeMenuScreen extends StatelessWidget {
  const HomeMenuScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: UasTheme.danger, size: 36),
        title: const Text('Keluar dari akun?', textAlign: TextAlign.center),
        content: const Text(
          'Sesi Anda akan diakhiri dan Anda perlu masuk kembali untuk membuka menu.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: UasTheme.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await AuthService().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final String email = user?.email ?? 'Pengguna';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text(
                          'UAS PBO',
                          style: TextStyle(
                            color: UasTheme.navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.4,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Keluar',
                      onPressed: () => _confirmLogout(context),
                      icon: const Icon(Icons.logout_rounded, color: UasTheme.ink),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Menu Utama',
                  style: TextStyle(
                    color: UasTheme.ink,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: UasTheme.muted, fontSize: 15),
                ),
                const SizedBox(height: 28),
                _MenuTile(
                  number: '01',
                  icon: Icons.center_focus_strong_outlined,
                  title: 'Computer Vision',
                  subtitle: 'Deteksi bahasa isyarat dengan TFLite',
                  onTap: () => _open(context, const CvModule()),
                ),
                const SizedBox(height: 12),
                _MenuTile(
                  number: '02',
                  icon: Icons.cloud_outlined,
                  title: 'Firebase (CRUD)',
                  subtitle: 'Pencatatan pengukuran listrik di Firestore',
                  onTap: () => _open(context, const ElektroModule()),
                ),
                const SizedBox(height: 12),
                _MenuTile(
                  number: '03',
                  icon: Icons.storage_outlined,
                  title: 'SQLite',
                  subtitle: 'Kuis acak dan pengelolaan soal sebagai Pengguna atau Admin',
                  onTap: () => _open(context, const QuizModule()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.number,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String number;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: UasTheme.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 28,
                child: Text(
                  number,
                  style: const TextStyle(
                    color: UasTheme.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: UasTheme.navy.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: UasTheme.navy, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: UasTheme.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: UasTheme.muted, fontSize: 13, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: UasTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}
