import 'dart:async';

import 'package:flutter/material.dart';

import 'elektro_theme.dart';
import 'measurement.dart';
import 'measurement_service.dart';

class AddTab extends StatefulWidget {
  const AddTab({super.key, required this.service, required this.onSaved});

  final MeasurementService service;
  final VoidCallback onSaved;

  @override
  State<AddTab> createState() => _AddTabState();
}

class _AddTabState extends State<AddTab> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _kwh = TextEditingController();
  final TextEditingController _voltage = TextEditingController();
  final TextEditingController _current = TextEditingController();
  final TextEditingController _device = TextEditingController();
  String _status = 'Normal';
  int _formVersion = 0;
  bool _saving = false;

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
    if (number == null) return 'Masukkan angka yang valid';
    if (number < 0) return 'Tidak boleh negatif';
    return null;
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    String? message;
    bool success = true;
    try {
      await widget.service.add(
        kwh: parseNumber(_kwh.text)!,
        voltage: parseNumber(_voltage.text)!,
        current: parseNumber(_current.text)!,
        deviceName: _device.text.trim(),
        status: _status,
      );
      message = 'Pengukuran berhasil disimpan';
    } on TimeoutException {
      // Firestore menyimpan antrean lokal dan mengirim saat koneksi pulih.
      message = 'Koneksi lambat, data akan terkirim saat online';
    } catch (e) {
      success = false;
      message = 'Gagal menyimpan: $e';
    }

    if (!mounted) return;
    setState(() => _saving = false);
    _toast(message);
    if (success) {
      _kwh.clear();
      _voltage.clear();
      _current.clear();
      _device.clear();
      setState(() {
        _status = 'Normal';
        _formVersion++;
      });
      widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    const TextInputType numberType = TextInputType.numberWithOptions(decimal: true);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Icon(Icons.electric_bolt_rounded, size: 64, color: Colors.amber),
                const SizedBox(height: 8),
                Text(
                  'Tambah Pengukuran Baru',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _kwh,
                  keyboardType: numberType,
                  textInputAction: TextInputAction.next,
                  decoration: ElektroTheme.input('kWh'),
                  validator: _numberValidator,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _voltage,
                  keyboardType: numberType,
                  textInputAction: TextInputAction.next,
                  decoration: ElektroTheme.input('Tegangan (V)'),
                  validator: _numberValidator,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _current,
                  keyboardType: numberType,
                  textInputAction: TextInputAction.next,
                  decoration: ElektroTheme.input('Arus (A)'),
                  validator: _numberValidator,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _device,
                  textInputAction: TextInputAction.done,
                  decoration: ElektroTheme.input('Nama Perangkat'),
                  validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Masukkan nama perangkat' : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  key: ValueKey<int>(_formVersion),
                  initialValue: _status,
                  isExpanded: true,
                  decoration: ElektroTheme.input('Status'),
                  items: kMeasurementStatuses
                      .map((String s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (String? value) => _status = value ?? 'Normal',
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: _saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : const Icon(Icons.save_rounded),
                  label: const Text('Simpan Pengukuran'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
