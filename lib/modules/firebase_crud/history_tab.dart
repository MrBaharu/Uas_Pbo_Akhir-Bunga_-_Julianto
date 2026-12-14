import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'elektro_theme.dart';
import 'filter_sheet.dart';
import 'measurement.dart';
import 'measurement_service.dart';
import 'measurement_views.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({
    super.key,
    required this.snapshot,
    required this.service,
    required this.onRetry,
  });

  final AsyncSnapshot<List<Measurement>> snapshot;
  final MeasurementService service;
  final VoidCallback onRetry;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  MeasurementFilter _filter = MeasurementFilter.all();

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openFilter() async {
    final MeasurementFilter? result = await showFilterSheet(
      context,
      title: 'Filter Riwayat',
      current: _filter,
      resetTo: MeasurementFilter.all(),
    );
    if (result != null && mounted) setState(() => _filter = result);
  }

  Future<void> _edit(Measurement item) async {
    final Measurement? updated = await showDialog<Measurement>(
      context: context,
      builder: (BuildContext dialogContext) => _EditDialog(item: item),
    );
    if (updated == null) return;
    try {
      await widget.service.update(updated);
      _toast('Data berhasil diperbarui');
    } catch (e) {
      _toast('Gagal memperbarui data: $e');
    }
  }

  Future<void> _delete(Measurement item) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Hapus?'),
        content: const Text('Data ini akan dihapus permanen.'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || item.id == null) return;
    try {
      await widget.service.delete(item.id!);
      _toast('Data berhasil dihapus');
    } catch (e) {
      _toast('Gagal menghapus data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        FilterHeader(title: 'Riwayat (${_filter.label})', onFilter: _openFilter),
        Expanded(child: _content()),
      ],
    );
  }

  Widget _content() {
    final AsyncSnapshot<List<Measurement>> snap = widget.snapshot;
    if (snap.hasError) {
      return ErrorView(error: snap.error!, onRetry: widget.onRetry);
    }
    if (!snap.hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    final List<Measurement> all = snap.data!;
    final List<Measurement> items = all.where(_filter.matches).toList();
    if (items.isEmpty) {
      return EmptyView(
        icon: Icons.filter_alt_off_rounded,
        title: 'Tidak ada data sesuai filter',
        subtitle: _filter.label,
        hint: all.isEmpty ? '(Belum ada pengukuran yang tercatat sama sekali)' : null,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final Measurement item = items[index];
        return _MeasurementCard(
          item: item,
          onEdit: () => _edit(item),
          onDelete: () => _delete(item),
        );
      },
    );
  }
}

class _MeasurementCard extends StatelessWidget {
  const _MeasurementCard({required this.item, required this.onEdit, required this.onDelete});

  final Measurement item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final Color color = ElektroTheme.statusColor(item.status);
    final String date = '${DateFormat('dd MMM yyyy').format(item.createdAt)} • ${DateFormat('HH:mm').format(item.createdAt)}';
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: color,
              foregroundColor: Colors.white,
              child: Text(item.status.isEmpty ? '?' : item.status.substring(0, 1)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${item.deviceName} - ${item.kwh.toStringAsFixed(2)} kWh',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(date, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    '${item.voltage.toStringAsFixed(1)} V • ${item.current.toStringAsFixed(2)} A • ${item.status}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onEdit,
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_rounded, color: Colors.blue),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_rounded, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditDialog extends StatefulWidget {
  const _EditDialog({required this.item});

  final Measurement item;

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _kwh;
  late final TextEditingController _voltage;
  late final TextEditingController _current;
  late final TextEditingController _device;
  late String _status;

  @override
  void initState() {
    super.initState();
    _kwh = TextEditingController(text: widget.item.kwh.toString());
    _voltage = TextEditingController(text: widget.item.voltage.toString());
    _current = TextEditingController(text: widget.item.current.toString());
    _device = TextEditingController(text: widget.item.deviceName);
    _status = kMeasurementStatuses.contains(widget.item.status) ? widget.item.status : 'Normal';
  }

  @override
  void dispose() {
    _kwh.dispose();
    _voltage.dispose();
    _current.dispose();
    _device.dispose();
    super.dispose();
  }

  String? _numberValidator(String? value) {
    final double? number = parseNumber(value);
    if (number == null) return 'Masukkan angka';
    if (number < 0) return 'Tidak boleh negatif';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      widget.item.copyWith(
        kwh: parseNumber(_kwh.text),
        voltage: parseNumber(_voltage.text),
        current: parseNumber(_current.text),
        deviceName: _device.text.trim(),
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const TextInputType numberType = TextInputType.numberWithOptions(decimal: true);
    return AlertDialog(
      title: const Text('Edit Pengukuran'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(controller: _kwh, keyboardType: numberType, decoration: const InputDecoration(labelText: 'kWh'), validator: _numberValidator),
              TextFormField(controller: _voltage, keyboardType: numberType, decoration: const InputDecoration(labelText: 'Tegangan (V)'), validator: _numberValidator),
              TextFormField(controller: _current, keyboardType: numberType, decoration: const InputDecoration(labelText: 'Arus (A)'), validator: _numberValidator),
              TextFormField(
                controller: _device,
                decoration: const InputDecoration(labelText: 'Perangkat'),
                validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Masukkan nama perangkat' : null,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _status,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Status'),
                items: kMeasurementStatuses
                    .map((String s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                    .toList(),
                onChanged: (String? value) => setState(() => _status = value ?? 'Normal'),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
        TextButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
