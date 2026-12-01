import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/plant.dart';
import '../models/reading.dart';
import '../models/watering_event.dart';
import 'esp32_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final Esp32Service esp32Service =
      Esp32Service(baseUrl: 'http://192.168.0.105');

  String? get _uid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _plantsRef {
    return _db.collection('users').doc(_uid).collection('plants');
  }

  CollectionReference<Map<String, dynamic>> _readingsRef(String plantId) {
    return _plantsRef.doc(plantId).collection('readings');
  }

  CollectionReference<Map<String, dynamic>> _wateringsRef(String plantId) {
    return _plantsRef.doc(plantId).collection('waterings');
  }

  Future<void> addPlant({
  required String name,
  required String species,
  Uint8List? imageBytes,
  String? fileName,
  String plantType = 'Універсальна',
  int minMoisture = 30,
  int maxMoisture = 70,
  String careNote = '',
}) async {
  if (_uid == null) {
    throw Exception('Користувач не авторизований');
  }

  String? imageUrl;

  if (imageBytes != null && fileName != null) {
    try {
      final ref = _storage
          .ref()
          .child('users')
          .child(_uid!)
          .child('plants')
          .child('${DateTime.now().millisecondsSinceEpoch}_$fileName');

      final metadata = SettableMetadata(contentType: 'image/jpeg');
      final uploadTask = ref.putData(imageBytes, metadata);

      final snapshot = await uploadTask.timeout(
        const Duration(seconds: 25),
        onTimeout: () {
          throw Exception(
            'Завантаження фото зависло або не завершилось вчасно',
          );
        },
      );

      imageUrl = await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Помилка завантаження фото в Storage: $e');
    }
  }

  await _plantsRef.add({
    'name': name,
    'species': species,
    'imageUrl': imageUrl,
    'plantType': plantType,
    'minMoisture': minMoisture,
    'maxMoisture': maxMoisture,
    'careNote': careNote,
    'createdAt': FieldValue.serverTimestamp(),
  });
}

  Stream<List<Plant>> getPlants() {
    if (_uid == null) return const Stream.empty();

    return _plantsRef.orderBy('createdAt', descending: true).snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          final createdAt = data['createdAt'] as Timestamp?;

          return Plant(
            id: doc.id,
            name: data['name'] ?? '',
            species: data['species'] ?? '',
            createdAt: createdAt?.toDate() ?? DateTime.now(),
            imageUrl: data['imageUrl'],
            plantType: data['plantType'] ?? 'Універсальна',
            minMoisture: (data['minMoisture'] ?? 30) as int,
            maxMoisture: (data['maxMoisture'] ?? 70) as int,
            careNote: data['careNote'] ?? '',
          );
        }).toList();
      },
    );
  }

  Stream<Plant?> getPlant(String plantId) {
    if (_uid == null) return const Stream.empty();

    return _plantsRef.doc(plantId).snapshots().map((doc) {
      if (!doc.exists) return null;

      final data = doc.data()!;
      final createdAt = data['createdAt'] as Timestamp?;

      return Plant(
        id: doc.id,
        name: data['name'] ?? '',
        species: data['species'] ?? '',
        createdAt: createdAt?.toDate() ?? DateTime.now(),
        imageUrl: data['imageUrl'],
        plantType: data['plantType'] ?? 'Універсальна',
        minMoisture: (data['minMoisture'] ?? 30) as int,
        maxMoisture: (data['maxMoisture'] ?? 70) as int,
        careNote: data['careNote'] ?? '',
      );
    });
  }

  Future<void> updatePlant({
  required String id,
  required String name,
  required String species,
  String? imageUrl,
  required String plantType,
  required int minMoisture,
  required int maxMoisture,
  required String careNote,
}) async {
  if (_uid == null) return;

  await _plantsRef.doc(id).update({
    'name': name,
    'species': species,
    'imageUrl': imageUrl,
    'plantType': plantType,
    'minMoisture': minMoisture,
    'maxMoisture': maxMoisture,
    'careNote': careNote,
  });
}

  Future<String?> uploadPlantImage({
    required String plantId,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    if (_uid == null) return null;

    final ref = _storage
        .ref()
        .child('users')
        .child(_uid!)
        .child('plants')
        .child(plantId)
        .child(fileName);

    await ref.putData(imageBytes);
    return await ref.getDownloadURL();
  }

  Future<void> updatePlantImage({
    required String plantId,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    if (_uid == null) return;

    final ref = _storage
        .ref()
        .child('users')
        .child(_uid!)
        .child('plants')
        .child(plantId)
        .child('${DateTime.now().millisecondsSinceEpoch}_$fileName');

    await ref.putData(imageBytes);
    final imageUrl = await ref.getDownloadURL();

    await _plantsRef.doc(plantId).update({
      'imageUrl': imageUrl,
    });
  }

  Future<void> deletePlant(String id) async {
    if (_uid == null) return;

    await _plantsRef.doc(id).delete();
  }

  Stream<List<Reading>> getReadings(String plantId) {
    if (_uid == null) return const Stream.empty();

    return _readingsRef(plantId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          final ts = data['timestamp'] as Timestamp?;

          return Reading(
            id: doc.id,
            plantId: plantId,
            soilMoisturePercent: data['soilMoisturePercent'] ?? 0,
            timestamp: ts?.toDate() ?? DateTime.now(),
          );
        }).toList();
      },
    );
  }

  Stream<List<WateringEvent>> getWaterings(String plantId) {
    if (_uid == null) return const Stream.empty();

    return _wateringsRef(plantId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          final ts = data['timestamp'] as Timestamp?;

          return WateringEvent(
            id: doc.id,
            plantId: plantId,
            note: data['note'] ?? '',
            timestamp: ts?.toDate() ?? DateTime.now(),
          );
        }).toList();
      },
    );
  }

  Future<void> addReading({
    required String plantId,
    required int soilMoisturePercent,
  }) async {
    if (_uid == null) return;

    await _readingsRef(plantId).add({
      'soilMoisturePercent': soilMoisturePercent,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addWatering({
    required String plantId,
    required String note,
  }) async {
    if (_uid == null) return;

    await _wateringsRef(plantId).add({
      'note': note,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<int?> fetchMoistureFromSensor() async {
    try {
      final data = await esp32Service.fetchMoisture();
      return data['moisture'] as int;
    } catch (_) {
      return null;
    }
  }

  Future<void> updateFromSensor(String plantId) async {
    final moisture = await fetchMoistureFromSensor();

    if (moisture != null) {
      await addReading(
        plantId: plantId,
        soilMoisturePercent: moisture,
      );
    }
  }
}