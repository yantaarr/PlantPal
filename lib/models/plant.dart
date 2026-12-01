class Plant {
  final String id;
  final String name;
  final String species;
  final DateTime createdAt;
  final String? imageUrl;

  final String plantType;
  final int minMoisture;
  final int maxMoisture;
  final String careNote;

  Plant({
    required this.id,
    required this.name,
    required this.species,
    required this.createdAt,
    this.imageUrl,
    this.plantType = 'Універсальна',
    this.minMoisture = 30,
    this.maxMoisture = 70,
    this.careNote = '',
  });
}