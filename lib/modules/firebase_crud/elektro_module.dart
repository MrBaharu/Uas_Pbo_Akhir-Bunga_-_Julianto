import 'package:elektro/core/module_back_button.dart';
import 'package:flutter/material.dart';

import 'add_tab.dart';
import 'dashboard_tab.dart';
import 'elektro_theme.dart';
import 'history_tab.dart';
import 'measurement.dart';
import 'measurement_service.dart';

/// Modul Firebase CRUD (proyek Elektro) tanpa halaman login tersendiri.
class ElektroModule extends StatelessWidget {
  const ElektroModule({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(data: ElektroTheme.light, child: const _ElektroScreen());
  }
}

class _ElektroScreen extends StatefulWidget {
  const _ElektroScreen();

  @override
  State<_ElektroScreen> createState() => _ElektroScreenState();
}

class _ElektroScreenState extends State<_ElektroScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final MeasurementService _service;
  late Stream<List<Measurement>> _stream;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _service = MeasurementService();
    _stream = _service.watchAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() => _stream = _service.watchAll());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const ModuleBackButton(),
        title: const Text('Elektro Dashboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const <Widget>[
            Tab(icon: Icon(Icons.dashboard_rounded), text: 'Dashboard'),
            Tab(icon: Icon(Icons.history_rounded), text: 'Riwayat'),
            Tab(icon: Icon(Icons.add_circle_rounded), text: 'Tambah'),
          ],
        ),
      ),
      body: StreamBuilder<List<Measurement>>(
        stream: _stream,
        builder: (BuildContext context, AsyncSnapshot<List<Measurement>> snapshot) {
          return TabBarView(
            controller: _tabController,
            children: <Widget>[
              DashboardTab(snapshot: snapshot, onRetry: _retry),
              HistoryTab(snapshot: snapshot, service: _service, onRetry: _retry),
              AddTab(service: _service, onSaved: () => _tabController.animateTo(1)),
            ],
          );
        },
      ),
    );
  }
}
