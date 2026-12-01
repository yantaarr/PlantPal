import 'package:firebase_database/firebase_database.dart';
import '../models/sensor_data.dart';

class RealtimeSensorService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  Stream<SensorData?> watchLatestData(String plantId) {
    return _db.child('plants/$plantId/latest').onValue.map((event) {
      final value = event.snapshot.value;

      if (value == null) return null;

      return SensorData.fromMap(value as Map<dynamic, dynamic>);
    });
  }

  Stream<List<SensorData>> watchSensorHistory(String plantId) {
    return _db.child('plants/$plantId/readings').onValue.map((event) {
      final value = event.snapshot.value;

      if (value == null) return [];

      final map = value as Map<dynamic, dynamic>;

      final list = map.entries.map((entry) {
        final item = entry.value as Map<dynamic, dynamic>;
        return SensorData.fromMap(item);
      }).toList();

      list.sort((a, b) {
        final aTime = a.updatedAt ?? 0;
        final bTime = b.updatedAt ?? 0;
        return bTime.compareTo(aTime);
      });

      return list;
    });
  }

  Future<void> requestRefresh(String plantId) async {
    await _db.child('plants/$plantId/commands/refresh').set({
      'requestedAt': ServerValue.timestamp,
      'status': 'pending',
    });
  }
}