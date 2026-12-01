class PlantLibraryItem {
  final String id;
  final String name;
  final String latinName;
  final String description;
  final int minMoisture;
  final int maxMoisture;
  final String light;
  final String watering;
  final String careTips;
  final String? imageUrl;

  PlantLibraryItem({
    required this.id,
    required this.name,
    required this.latinName,
    required this.description,
    required this.minMoisture,
    required this.maxMoisture,
    required this.light,
    required this.watering,
    required this.careTips,
    this.imageUrl,
  });
}