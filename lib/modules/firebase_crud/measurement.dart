import 'package:cloud_firestore/cloud_firestore.dart';

/// Status pengukuran yang tersedia.
const List<String> kMeasurementStatuses = <String>['Normal', 'Warning', 'Error'];

/// Model satu data pengukuran listrik.
class Measurement {
  const Measurement({
    this.id,
    required this.userId,
    required this.kwh,
    required this.voltage,
    required this.current,
    required this.deviceName,
    required this.status,
    required this.createdAt,
  });

  final String? id;
  final String userId;
  final double kwh;
  final double voltage;
  final double current;
  final String deviceName;
  final String status;
  final DateTime createdAt;

  factory Measurement.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    final Object? rawDate = data['createdAt'];
    return Measurement(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      kwh: _toDouble(data['kwh']),
      voltage: _toDouble(data['voltage']),
      current: _toDouble(data['current']),
      deviceName: (data['deviceName'] as String?) ?? '-',
      status: (data['status'] as String?) ?? 'Normal',
      createdAt: rawDate is Timestamp ? rawDate.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'kwh': kwh,
      'voltage': voltage,
      'current': current,
      'deviceName': deviceName,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Measurement copyWith({
    double? kwh,
    double? voltage,
    double? current,
    String? deviceName,
    String? status,
  }) {
    return Measurement(
      id: id,
      userId: userId,
      kwh: kwh ?? this.kwh,
      voltage: voltage ?? this.voltage,
      current: current ?? this.current,
      deviceName: deviceName ?? this.deviceName,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  static double _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

double? parseNumber(String? text) {
  if (text == null) return null;
  return double.tryParse(text.trim().replaceAll(',', '.'));
}

/// Aturan filter (status + periode) untuk Dashboard dan Riwayat.
class MeasurementFilter {
  const MeasurementFilter({this.status = 'Semua', this.start, this.end});

  final String status;
  final DateTime? start;
  final DateTime? end;

  factory MeasurementFilter.thisMonth() {
    final DateTime now = DateTime.now();
    return MeasurementFilter(
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month + 1, 0),
    );
  }

  factory MeasurementFilter.all() => const MeasurementFilter();

  bool matches(Measurement item) {
    if (status != 'Semua' && item.status != status) return false;
    final DateTime? s = start;
    if (s != null && item.createdAt.isBefore(DateTime(s.year, s.month, s.day))) {
      return false;
    }
    final DateTime? e = end;
    if (e != null && !item.createdAt.isBefore(DateTime(e.year, e.month, e.day + 1))) {
      return false;
    }
    return true;
  }

  bool get isAll => status == 'Semua' && start == null && end == null;

  bool get isThisMonth {
    final MeasurementFilter month = MeasurementFilter.thisMonth();
    return status == 'Semua' && _sameDay(start, month.start) && _sameDay(end, month.end);
  }

  String get label {
    if (isThisMonth) return 'Bulan Ini';
    if (isAll) return 'Semua Data';
    final List<String> parts = <String>[];
    if (status != 'Semua') parts.add(status);
    if (start != null || end != null) {
      parts.add('${_fmt(start)} - ${_fmt(end)}');
    }
    return parts.join(' • ');
  }

  static bool _sameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String _fmt(DateTime? d) {
    if (d == null) return '...';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}
