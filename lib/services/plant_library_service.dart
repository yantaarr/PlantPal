import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/plant_library_item.dart';

class PlantLibraryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _libraryRef {
    return _db.collection('plant_library');
  }

  Stream<List<PlantLibraryItem>> getLibraryPlants() {
    return _libraryRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        return PlantLibraryItem(
          id: doc.id,
          name: data['name'] ?? '',
          latinName: data['latinName'] ?? '',
          description: data['description'] ?? '',
          minMoisture: (data['minMoisture'] ?? 30) as int,
          maxMoisture: (data['maxMoisture'] ?? 70) as int,
          light: data['light'] ?? '',
          watering: data['watering'] ?? '',
          careTips: data['careTips'] ?? '',
          imageUrl: data['imageUrl'],
        );
      }).toList();
    });
  }

  Stream<PlantLibraryItem?> getLibraryPlant(String id) {
    return _libraryRef.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;

      final data = doc.data()!;
      return PlantLibraryItem(
        id: doc.id,
        name: data['name'] ?? '',
        latinName: data['latinName'] ?? '',
        description: data['description'] ?? '',
        minMoisture: (data['minMoisture'] ?? 30) as int,
        maxMoisture: (data['maxMoisture'] ?? 70) as int,
        light: data['light'] ?? '',
        watering: data['watering'] ?? '',
        careTips: data['careTips'] ?? '',
        imageUrl: data['imageUrl'],
      );
    });
  }
}