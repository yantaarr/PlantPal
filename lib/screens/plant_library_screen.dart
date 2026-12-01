import 'package:flutter/material.dart';

import '../models/plant_library_item.dart';
import '../services/plant_library_service.dart';
import 'plant_library_detail_screen.dart';

class PlantLibraryScreen extends StatefulWidget {
  const PlantLibraryScreen({super.key});

  @override
  State<PlantLibraryScreen> createState() => _PlantLibraryScreenState();
}

class _PlantLibraryScreenState extends State<PlantLibraryScreen> {
  final PlantLibraryService libraryService = PlantLibraryService();
  final TextEditingController _searchCtrl = TextEditingController();

  late final Stream<List<PlantLibraryItem>> _libraryStream;

  String _query = '';

  @override
  void initState() {
    super.initState();
    _libraryStream = libraryService.getLibraryPlants();
  }

  String _normalize(String? value) {
    return (value ?? '').toLowerCase().trim();
  }

  List<PlantLibraryItem> _filterPlants(
    List<PlantLibraryItem> plants,
    String query,
  ) {
    final q = _normalize(query);

    if (q.isEmpty) return plants;

    return plants.where((plant) {
      final name = _normalize(plant.name);
      final latinName = _normalize(plant.latinName);
      final careTips = _normalize(plant.careTips);
      final light = _normalize(plant.light);
      final description = _normalize(plant.description);

      return name.contains(q) ||
          latinName.contains(q) ||
          careTips.contains(q) ||
          light.contains(q) ||
          description.contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: Colors.white.withOpacity(0.22),
        border: Border.all(
          color: Colors.white.withOpacity(0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A5335).withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _libraryHeader(BuildContext context) {
    return Container(
      height: 290,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        color: const Color(0xFF4A5335),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A5335).withOpacity(0.20),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -25,
            left: -25,
            child: Container(
              width: 190,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.14),
                borderRadius: BorderRadius.circular(90),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: -45,
            child: Container(
              width: 230,
              height: 190,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.10),
                borderRadius: BorderRadius.circular(120),
              ),
            ),
          ),
          Positioned(
            bottom: 28,
            right: 0,
            child: Container(
              width: 180,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(90),
              ),
            ),
          ),
          Positioned(
            bottom: -10,
            left: 70,
            child: Container(
              width: 180,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.08),
                borderRadius: BorderRadius.circular(60),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Довідник\nрослин',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Знайди рослину та дізнайся про її вологість, освітлення і базовий догляд',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.88),
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.14),
                    ),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Пошук рослини...',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.72),
                      ),
                      prefixIcon:
                          const Icon(Icons.search, color: Colors.white),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _query = '';
                                });
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _query = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _plantImage(PlantLibraryItem plant) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: const Color(0xFF4A5335).withOpacity(0.10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: plant.imageUrl != null && plant.imageUrl!.isNotEmpty
            ? Image.network(
                plant.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _fallbackInitial(plant);
                },
              )
            : _fallbackInitial(plant),
      ),
    );
  }

  Widget _fallbackInitial(PlantLibraryItem plant) {
    return Center(
      child: Text(
        plant.name.isNotEmpty ? plant.name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: Color(0xFF4A5335),
        ),
      ),
    );
  }

  Widget _moistureChip(PlantLibraryItem plant) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF4A5335).withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${plant.minMoisture}% – ${plant.maxMoisture}%',
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _libraryPlantCard(BuildContext context, PlantLibraryItem plant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.24),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withOpacity(0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A5335).withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PlantLibraryDetailScreen(plantId: plant.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              _plantImage(plant),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plant.latinName.isEmpty
                          ? 'Латинська назва не вказана'
                          : plant.latinName,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    _moistureChip(plant),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8CDC7),
              Color(0xFFF6D8D3),
              Color(0xFFF9E7E3),
            ],
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<List<PlantLibraryItem>>(
            stream: _libraryStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final allPlants = snapshot.data ?? [];
              final plants = _filterPlants(allPlants, _query);

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _libraryHeader(context),
                  const SizedBox(height: 22),
                  _sectionCard(
                    child: Row(
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            color: const Color(0xFF4A5335).withOpacity(0.12),
                          ),
                          child: const Icon(Icons.eco_outlined, size: 34),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'База знань',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Усього рослин у довіднику: ${plants.length}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (plants.isEmpty)
                    _sectionCard(
                      child: Text(
                        _query.isEmpty
                            ? 'Поки що довідник порожній'
                            : 'Нічого не знайдено',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  else
                    ...plants.map((plant) => _libraryPlantCard(context, plant)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}