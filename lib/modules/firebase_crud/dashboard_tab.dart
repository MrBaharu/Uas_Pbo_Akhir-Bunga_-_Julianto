import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'filter_sheet.dart';
import 'measurement.dart';
import 'measurement_views.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key, required this.snapshot, required this.onRetry});

  final AsyncSnapshot<List<Measurement>> snapshot;
  final VoidCallback onRetry;

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  MeasurementFilter _filter = MeasurementFilter.thisMonth();

  Future<void> _openFilter() async {
    final MeasurementFilter? result = await showFilterSheet(
      context,
      title: 'Filter Dashboard',
      current: _filter,
      resetTo: MeasurementFilter.thisMonth(),
    );
    if (result != null && mounted) setState(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        FilterHeader(title: 'Dashboard (${_filter.label})', onFilter: _openFilter),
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
    final List<Measurement> items = snap.data!.where(_filter.matches).toList();
    if (items.isEmpty) {
      return EmptyView(
        icon: Icons.show_chart_rounded,
        title: 'Belum ada data untuk dashboard',
        subtitle: _filter.label,
      );
    }

    final double totalKwh = items.fold<double>(0, (double s, Measurement m) => s + m.kwh);
    final double avgVoltage = items.fold<double>(0, (double s, Measurement m) => s + m.voltage) / items.length;
    final double avgCurrent = items.fold<double>(0, (double s, Measurement m) => s + m.current) / items.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: <Widget>[
        Card(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Ringkasan Pemakaian', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${_filter.label} • ${items.length} pengukuran', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                const SizedBox(height: 14),
                StatTile(icon: Icons.bolt_rounded, color: Colors.amber.shade800, label: 'Total kWh', value: '${totalKwh.toStringAsFixed(2)} kWh'),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: StatTile(icon: Icons.electric_meter_rounded, color: Colors.orange, label: 'Rata-rata Tegangan', value: '${avgVoltage.toStringAsFixed(1)} V'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(icon: Icons.power_rounded, color: Colors.deepOrange, label: 'Rata-rata Arus', value: '${avgCurrent.toStringAsFixed(2)} A'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Grafik Pemakaian kWh', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('Total kWh per hari sesuai filter dashboard.', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                const SizedBox(height: 16),
                SizedBox(height: 240, child: _UsageChart(items: items)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _UsageChart extends StatelessWidget {
  const _UsageChart({required this.items});

  final List<Measurement> items;

  @override
  Widget build(BuildContext context) {
    // Jumlahkan kWh per hari.
    final Map<DateTime, double> perDay = <DateTime, double>{};
    for (final Measurement m in items) {
      final DateTime day = DateTime(m.createdAt.year, m.createdAt.month, m.createdAt.day);
      perDay[day] = (perDay[day] ?? 0) + m.kwh;
    }
    final List<DateTime> days = perDay.keys.toList()..sort();
    final List<FlSpot> spots = <FlSpot>[
      for (int i = 0; i < days.length; i++) FlSpot(i.toDouble(), perDay[days[i]]!),
    ];

    double maxValue = 0;
    for (final FlSpot s in spots) {
      if (s.y > maxValue) maxValue = s.y;
    }
    final double maxY = maxValue <= 0 ? 1 : maxValue * 1.25;
    final double interval = maxY / 4;
    final int step = days.length <= 5 ? 1 : (days.length / 5).ceil();
    final Color color = Colors.amber.shade800;

    return LineChart(
      LineChartData(
        minX: days.length == 1 ? -1 : 0,
        maxX: days.length == 1 ? 1 : (days.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: interval),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: interval,
              getTitlesWidget: (double value, TitleMeta meta) {
                return Text(
                  value.toStringAsFixed(maxY < 10 ? 1 : 0),
                  style: const TextStyle(fontSize: 11),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (double value, TitleMeta meta) {
                if (value != value.roundToDouble()) return const SizedBox.shrink();
                final int index = value.toInt();
                if (index < 0 || index >= days.length || index % step != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(DateFormat('dd/MM').format(days[index]), style: const TextStyle(fontSize: 11)),
                );
              },
            ),
          ),
        ),
        lineBarsData: <LineChartBarData>[
          LineChartBarData(
            spots: spots,
            isCurved: spots.length > 2,
            color: color,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.15)),
          ),
        ],
      ),
    );
  }
}
