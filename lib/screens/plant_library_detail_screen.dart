import 'package:flutter/material.dart';

import '../models/plant_library_item.dart';
import '../services/plant_library_service.dart';

class PlantLibraryDetailScreen extends StatelessWidget {
  final String plantId;

  const PlantLibraryDetailScreen({
    super.key,
    required this.plantId,
  });

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Colors.white.withOpacity(0.24),
        border: Border.all(
          color: Colors.white.withOpacity(0.30),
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

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF4A5335).withOpacity(0.92),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A5335).withOpacity(0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFF8CDC7), size: 22),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              color: const Color(0xFFF8CDC7).withOpacity(0.86),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFF8CDC7),
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackInitial(PlantLibraryItem plant) {
    return Center(
      child: Text(
        plant.name.isNotEmpty ? plant.name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 72,
          fontWeight: FontWeight.w700,
          color: Color(0xFF4A5335),
        ),
      ),
    );
  }

  Widget _heroImage(BuildContext context, PlantLibraryItem plant) {
    return Container(
      height: 390,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        color: const Color(0xFF4A5335).withOpacity(0.12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A5335).withOpacity(0.14),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: SizedBox.expand(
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
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.08),
                    Colors.black.withOpacity(0.04),
                    Colors.black.withOpacity(0.42),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.82),
                borderRadius: BorderRadius.circular(999),
              ),
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new),
              ),
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 46,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  plant.latinName.isEmpty
                      ? 'Латинська назва не вказана'
                      : plant.latinName,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.92),
                    fontSize: 16,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = PlantLibraryService();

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
          child: StreamBuilder<PlantLibraryItem?>(
            stream: service.getLibraryPlant(plantId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final plant = snapshot.data;

              if (plant == null) {
                return const Center(
                  child: Text('Рослину не знайдено'),
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _heroImage(context, plant),

                  Transform.translate(
                    offset: const Offset(0, -16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 24, 18, 22),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(34),
                        color: Colors.white.withOpacity(0.90),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4A5335).withOpacity(0.10),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Коротко про рослину',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            plant.description.isEmpty
                                ? 'Опис поки що не додано.'
                                : plant.description,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),

                          const SizedBox(height: 24),

                          SizedBox(
                            height: 175,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _infoCard(
                                    icon: Icons.opacity_outlined,
                                    title: 'Вологість',
                                    value:
                                        '${plant.minMoisture}% – ${plant.maxMoisture}%',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _infoCard(
                                    icon: Icons.wb_sunny_outlined,
                                    title: 'Освітлення',
                                    value: plant.light.isEmpty
                                        ? 'Не вказано'
                                        : plant.light,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          _sectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Полив',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  plant.watering.isEmpty
                                      ? 'Інформацію про полив не додано.'
                                      : plant.watering,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          _sectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Поради по догляду',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  plant.careTips.isEmpty
                                      ? 'Поради по догляду поки що не додано.'
                                      : plant.careTips,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}