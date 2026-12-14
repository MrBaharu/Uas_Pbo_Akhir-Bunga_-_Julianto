import 'package:elektro/core/module_back_button.dart';
import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'core/password_hasher.dart';
import 'models/app_user.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/user/user_shell.dart';
import 'services/database_service.dart';
import 'widgets/gradient_header.dart';

/// Pintu masuk modul SQLite: memilih peran Pengguna atau Admin (tanpa login).
class QuizModule extends StatefulWidget {
  const QuizModule({super.key});

  @override
  State<QuizModule> createState() => _QuizModuleState();
}

class _QuizModuleState extends State<QuizModule> {
  late Future<void> _ready;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _ready = _prepareDatabase();
  }

  Future<void> _prepareDatabase() async {
    await DatabaseService.instance.database;
    await _loadUsers();
  }

  /// Mengambil (atau membuat) akun bawaan agar poin & riwayat selalu terbaru.
  Future<_QuizUsers> _loadUsers() async {
    final DatabaseService db = DatabaseService.instance;

    AppUser? admin = await db.findUserByUsername('admin');
    if (admin == null) {
      final AdminUser created = AdminUser(
        name: 'Administrator',
        username: 'admin',
        passwordHash: PasswordHasher.hash('admin123'),
      );
      created.id = await db.insertUser(created);
      admin = created;
    }

    AppUser? participant = await db.findUserByUsername('peserta');
    if (participant == null) {
      final RegularUser created = RegularUser(
        name: 'Peserta UAS',
        username: 'peserta',
        passwordHash: PasswordHasher.hash('peserta123'),
      );
      created.id = await db.insertUser(created);
      participant = created;
    }

    return _QuizUsers(admin: admin, participant: participant as RegularUser);
  }

  void _retry() {
    setState(() {
      _ready = _prepareDatabase();
    });
  }

  Future<void> _enter({required bool asAdmin}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final _QuizUsers users = await _loadUsers();
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext routeContext) {
            void backToRoles() => Navigator.of(routeContext).pop();
            if (asAdmin) {
              return AdminShell(user: users.admin, onLogout: backToRoles);
            }
            return UserShell(user: users.participant, onLogout: backToRoles);
          },
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Database tidak dapat dibuka. Silakan coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const ModuleBackButton(),
        title: const Text('SQLite'),
      ),
      body: FutureBuilder<void>(
        future: _ready,
        builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.error_outline_rounded, size: 56, color: AppTheme.danger),
                    const SizedBox(height: 12),
                    const Text('Database tidak dapat dibuka.', textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text('${snapshot.error}', textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 16),
                    OutlinedButton(onPressed: _retry, child: const Text('Coba Lagi')),
                  ],
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: <Widget>[
              const GradientHeader(
                title: 'Quizify PBO',
                subtitle: 'Pilih peran untuk melanjutkan.',
                icon: Icons.storage_rounded,
              ),
              const SizedBox(height: 24),
              Text('Masuk sebagai', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              _RoleCard(
                icon: Icons.person_rounded,
                color: AppTheme.primary,
                title: 'Pengguna',
                description: 'Ikuti sesi kuis acak, lihat riwayat, dan kumpulkan poin.',
                enabled: !_busy,
                onTap: () => _enter(asAdmin: false),
              ),
              const SizedBox(height: 14),
              _RoleCard(
                icon: Icons.admin_panel_settings_rounded,
                color: AppTheme.secondary,
                title: 'Admin',
                description: 'Kelola bank soal, pantau dashboard statistik, dan lihat akun.',
                enabled: !_busy,
                onTap: () => _enter(asAdmin: true),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuizUsers {
  const _QuizUsers({required this.admin, required this.participant});

  final AppUser admin;
  final RegularUser participant;
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: <Widget>[
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTheme.textSecondary, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
