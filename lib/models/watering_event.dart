class WateringEvent {
  final String id;
  final String plantId;
  final DateTime timestamp;
  final String note;

  WateringEvent({
    required this.id,
    required this.plantId,
    required this.timestamp,
    required this.note,
  });
}
