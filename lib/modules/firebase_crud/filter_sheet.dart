import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'elektro_theme.dart';
import 'measurement.dart';

/// Menampilkan bottom sheet filter. Mengembalikan filter baru (atau null jika ditutup).
Future<MeasurementFilter?> showFilterSheet(
  BuildContext context, {
  required String title,
  required MeasurementFilter current,
  required MeasurementFilter resetTo,
}) {
  return showModalBottomSheet<MeasurementFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => _FilterSheet(title: title, current: current, resetTo: resetTo),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.title, required this.current, required this.resetTo});

  final String title;
  final MeasurementFilter current;
  final MeasurementFilter resetTo;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status;
  DateTime? _start;
  DateTime? _end;

  @override
  void initState() {
    super.initState();
    _apply(widget.current);
  }

  void _apply(MeasurementFilter filter) {
    _status = filter.status;
    _start = filter.start;
    _end = filter.end;
  }

  String _fmt(DateTime? date, String empty) {
    return date == null ? empty : DateFormat('dd MMM yyyy').format(date);
  }

  Future<void> _pick({required bool isStart}) async {
    final DateTime initial = (isStart ? _start : _end) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end != null && _end!.isBefore(picked)) _end = picked;
      } else {
        _end = picked;
        if (_start != null && _start!.isAfter(picked)) _start = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String> options = <String>['Semua', ...kMeasurementStatuses];
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text('Status', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((String option) {
                final bool selected = _status == option;
                final Color base = option == 'Semua' ? Colors.amber : ElektroTheme.statusColor(option);
                return ChoiceChip(
                  label: Text(option),
                  selected: selected,
                  selectedColor: base.withValues(alpha: 0.35),
                  onSelected: (_) => setState(() => _status = option),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            const Text('Periode', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pick(isStart: true),
                    child: Text(_fmt(_start, 'Mulai'), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text('–'),
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pick(isStart: false),
                    child: Text(_fmt(_end, 'Selesai'), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                TextButton(
                  onPressed: () => setState(() => _apply(widget.resetTo)),
                  child: const Text('Reset di sini'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(
                    MeasurementFilter(status: _status, start: _start, end: _end),
                  ),
                  child: const Text('Terapkan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
