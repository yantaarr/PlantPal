class Reading {
  final String id;
  final String plantId;
  final int soilMoisturePercent; // 0..100
  final DateTime timestamp;

  Reading({
    required this.id,
    required this.plantId,
    required this.soilMoisturePercent,
    required this.timestamp,
  });
}
