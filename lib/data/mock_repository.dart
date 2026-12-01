import 'package:uuid/uuid.dart';

import '../models/plant.dart';
import '../models/reading.dart';
import '../models/watering_event.dart';
import '../services/esp32_service.dart';

class MockRepository {
  final _uuid = const Uuid();

  final Esp32Service esp32Service =
      Esp32Service(baseUrl: 'http://192.168.0.200');

  late final List<Plant> _plants = [
    Plant(
      id: _uuid.v4(),
      name: 'Монстера',
      species: 'Monstera deliciosa',
      createdAt: DateTime.now().subtract(const Duration(days: 12)),
    ),
    Plant(
      id: _uuid.v4(),
      name: 'Фікус',
      species: 'Ficus elastica',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
  ];

  final List<Reading> _readings = [];
  final List<WateringEvent> _waterings = [];

  MockRepository();

  List<Plant> getPlants() => List.unmodifiable(_plants);

  List<Reading> getReadings(String plantId) =>
      _readings.where((r) => r.plantId == plantId).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

  List<WateringEvent> getWaterings(String plantId) =>
      _waterings.where((w) => w.plantId == plantId).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

  void addReading({
    required String plantId,
    required int soilMoisturePercent,
  }) {
    _readings.add(
      Reading(
        id: _uuid.v4(),
        plantId: plantId,
        soilMoisturePercent: soilMoisturePercent,
        timestamp: DateTime.now(),
      ),
    );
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
      addReading(
        plantId: plantId,
        soilMoisturePercent: moisture,
      );
    }
  }

  void addWatering(String plantId, String note) {
    _waterings.add(
      WateringEvent(
        id: _uuid.v4(),
        plantId: plantId,
        timestamp: DateTime.now(),
        note: note,
      ),
    );
  }

  void addPlant({
    required String name,
    String species = '',
  }) {
    _plants.add(
      Plant(
        id: _uuid.v4(),
        name: name,
        species: species,
        createdAt: DateTime.now(),
      ),
    );
  }

  void deletePlant(String plantId) {
    _plants.removeWhere((p) => p.id == plantId);
    _readings.removeWhere((r) => r.plantId == plantId);
    _waterings.removeWhere((w) => w.plantId == plantId);
  }

  void updatePlant({
    required String id,
    required String name,
    required String species,
  }) {
    final i = _plants.indexWhere((p) => p.id == id);
    if (i == -1) return;

    _plants[i] = Plant(
      id: _plants[i].id,
      name: name,
      species: species,
      createdAt: _plants[i].createdAt,
    );
  }
}