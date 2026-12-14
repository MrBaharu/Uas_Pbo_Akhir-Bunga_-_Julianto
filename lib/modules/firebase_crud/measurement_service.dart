import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'measurement.dart';

/// Operasi CRUD Firestore untuk koleksi `pengukuran`.
class MeasurementService {
  MeasurementService({FirebaseFirestore? firestore})
      : _col = (firestore ?? FirebaseFirestore.instance).collection(collectionName);

  static const String collectionName = 'pengukuran';
  static const Duration writeTimeout = Duration(seconds: 10);

  final CollectionReference<Map<String, dynamic>> _col;

  String get userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  /// READ: stream data milik user yang sedang login (terbaru di atas).
  Stream<List<Measurement>> watchAll() {
    return _col.where('userId', isEqualTo: userId).snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) {
        final List<Measurement> items = snapshot.docs.map(Measurement.fromDoc).toList();
        items.sort((Measurement a, Measurement b) => b.createdAt.compareTo(a.createdAt));
        return items;
      },
    );
  }

  /// CREATE
  Future<void> add({
    required double kwh,
    required double voltage,
    required double current,
    required String deviceName,
    required String status,
  }) {
    final Measurement item = Measurement(
      userId: userId,
      kwh: kwh,
      voltage: voltage,
      current: current,
      deviceName: deviceName,
      status: status,
      createdAt: DateTime.now(),
    );
    return _col.add(item.toMap()).then((_) {}).timeout(writeTimeout);
  }

  /// UPDATE
  Future<void> update(Measurement item) {
    final String? id = item.id;
    if (id == null) {
      return Future<void>.error(ArgumentError('ID data tidak ditemukan.'));
    }
    return _col.doc(id).update(<String, dynamic>{
      'kwh': item.kwh,
      'voltage': item.voltage,
      'current': item.current,
      'deviceName': item.deviceName,
      'status': item.status,
    }).timeout(writeTimeout);
  }

  /// DELETE
  Future<void> delete(String id) {
    return _col.doc(id).delete().timeout(writeTimeout);
  }
}
