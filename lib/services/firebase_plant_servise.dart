import 'package:firebase_database/firebase_database.dart';
import '../models/sensor_data.dart';

class FirebasePlantService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  Stream<SensorData?> watchLatestData(String plantId) {
    return _db.child('plants/$plantId/latest').onValue.map((event) {
      final value = event.snapshot.value;

      if (value == null) {
        return null;
      }

      final map = value as Map<dynamic, dynamic>;
      return SensorData.fromMap(map);
    });
  }
}