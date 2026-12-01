import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/plant.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'plant_detail_screen.dart';
import 'profile_screen.dart';
import 'plant_library_screen.dart';

class PlantsScreen extends StatefulWidget {
  const PlantsScreen({super.key});

  @override
  State<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> {
  final authService = AuthService();
  final firestoreService = FirestoreService();
  final TextEditingController _searchCtrl = TextEditingController();

  late final Stream<List<Plant>> _plantsStream;

  String _query = '';

  @override
  void initState() {
    super.initState();
    _plantsStream = firestoreService.getPlants();
  }

  String _normalize(String? value) {
    return (value ?? '').toLowerCase().trim();
  }

  List<Plant> _filterPlants(List<Plant> plants, String query) {
    final q = _normalize(query);

    if (q.isEmpty) return plants;

    return plants.where((plant) {
      final name = _normalize(plant.name);
      final species = _normalize(plant.species);
      final type = _normalize(plant.plantType);
      final careNote = _normalize(plant.careNote);

      return name.contains(q) ||
          species.contains(q) ||
          type.contains(q) ||
          careNote.contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddPlantDialog() async {
    final nameCtrl = TextEditingController();
    final speciesCtrl = TextEditingController();
    final typeCtrl = TextEditingController(text: 'Універсальна');
    final minCtrl = TextEditingController(text: '30');
    final maxCtrl = TextEditingController(text: '70');
    final noteCtrl = TextEditingController();
    final picker = ImagePicker();

    Uint8List? imageBytes;
    String? fileName;
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> pickImage() async {
            try {
              final picked = await picker.pickImage(
                source: ImageSource.gallery,
              );
              if (picked != null) {
                final bytes = await picked.readAsBytes();
                setDialogState(() {
                  imageBytes = bytes;
                  fileName = picked.name;
                });
              }
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(content: Text('Помилка вибору фото: $e')),
              );
            }
          }

          Future<void> savePlant() async {
            if (nameCtrl.text.trim().isEmpty) {
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(content: Text('Введи назву рослини')),
              );
              return;
            }

            setDialogState(() {
              isSaving = true;
            });

            try {
              await firestoreService.addPlant(
                name: nameCtrl.text.trim(),
                species: speciesCtrl.text.trim(),
                imageBytes: imageBytes,
                fileName: fileName,
                plantType: typeCtrl.text.trim().isEmpty
                    ? 'Універсальна'
                    : typeCtrl.text.trim(),
                minMoisture: int.tryParse(minCtrl.text.trim()) ?? 30,
                maxMoisture: int.tryParse(maxCtrl.text.trim()) ?? 70,
                careNote: noteCtrl.text.trim(),
              );

              if (!mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(content: Text('Рослину додано')),
              );
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text('Помилка збереження: ${e.toString()}'),
                  duration: const Duration(seconds: 6),
                ),
              );
            } finally {
              if (mounted) {
                setDialogState(() {
                  isSaving = false;
                });
              }
            }
          }

          return AlertDialog(
            title: const Text('Додати рослину'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: isSaving ? null : pickImage,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFF4A5335).withOpacity(0.12),
                        ),
                      ),
                      child: imageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.memory(
                                imageBytes!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(Icons.add_a_photo_outlined, size: 30),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Назва'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: speciesCtrl,
                    decoration: const InputDecoration(labelText: 'Вид'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: typeCtrl,
                    decoration: const InputDecoration(labelText: 'Тип рослини'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Мінімальна вологість (%)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Максимальна вологість (%)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Нотатка по догляду',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                child: const Text('Скасувати'),
              ),
              FilledButton(
                onPressed: isSaving ? null : savePlant,
                child: Text(isSaving ? 'Збереження...' : 'Зберегти'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showEditPlantDialog(Plant plant) async {
    final nameCtrl = TextEditingController(text: plant.name);
    final speciesCtrl = TextEditingController(text: plant.species);
    final typeCtrl = TextEditingController(text: plant.plantType);
    final minCtrl = TextEditingController(text: plant.minMoisture.toString());
    final maxCtrl = TextEditingController(text: plant.maxMoisture.toString());
    final noteCtrl = TextEditingController(text: plant.careNote);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Редагувати рослину'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Назва'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: speciesCtrl,
                decoration: const InputDecoration(labelText: 'Вид'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: typeCtrl,
                decoration: const InputDecoration(labelText: 'Тип рослини'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: minCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Мінімальна вологість (%)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: maxCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Максимальна вологість (%)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Нотатка по догляду',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () async {
              await firestoreService.updatePlant(
                id: plant.id,
                name: nameCtrl.text.trim(),
                species: speciesCtrl.text.trim(),
                imageUrl: plant.imageUrl,
                plantType: typeCtrl.text.trim().isEmpty
                    ? 'Універсальна'
                    : typeCtrl.text.trim(),
                minMoisture: int.tryParse(minCtrl.text.trim()) ?? 30,
                maxMoisture: int.tryParse(maxCtrl.text.trim()) ?? 70,
                careNote: noteCtrl.text.trim(),
              );
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(Plant plant) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Видалити рослину?'),
        content: Text('“${plant.name}” буде видалено.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await firestoreService.deletePlant(plant.id);
    }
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

  Widget _plantsHeader(BuildContext context) {
    return Container(
      height: 310,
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
                const Spacer(),
                const Text(
                  'Мої\nрослини',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Доглядай за рослинами, стеж за вологістю, редагуй записи та швидко знаходь потрібну рослину',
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
                      hintText: 'Пошук за назвою, видом або типом...',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.72),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Colors.white,
                      ),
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

  Widget _quickActionCard({
    required String title,
    required IconData icon,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
    String? trailingText,
  }) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: foreground, size: 26),
              const Spacer(),
              if (trailingText != null)
                Text(
                  trailingText,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (trailingText != null) const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  color: foreground,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featuredPlantCard({
    required BuildContext context,
    required Plant plant,
    required VoidCallback onTap,
  }) {
    const chive = Color(0xFF4A5335);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.24),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withOpacity(0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: chive.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: chive.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: plant.imageUrl != null && plant.imageUrl!.isNotEmpty
                      ? Hero(
                          tag: 'plant_${plant.id}',
                          child: Image.network(
                            plant.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _fallbackFeaturedInitial(plant);
                            },
                          ),
                        )
                      : _fallbackFeaturedInitial(plant),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      plant.species.isEmpty
                          ? 'Вид не визначено'
                          : plant.species,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${plant.plantType} • ${plant.minMoisture}%–${plant.maxMoisture}%',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: chive.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text('Переглянути деталі'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _listPlantImage(Plant plant) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFF4A5335).withOpacity(0.12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: plant.imageUrl != null && plant.imageUrl!.isNotEmpty
            ? Hero(
                tag: 'plant_${plant.id}',
                child: Image.network(
                  plant.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _fallbackListInitial(plant);
                  },
                ),
              )
            : _fallbackListInitial(plant),
      ),
    );
  }

  Widget _fallbackFeaturedInitial(Plant plant) {
    return Center(
      child: Text(
        plant.name.isNotEmpty ? plant.name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _fallbackListInitial(Plant plant) {
    return Center(
      child: Text(
        plant.name.isNotEmpty ? plant.name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const chive = Color(0xFF4A5335);
    const darkCard = Color(0xFF4A5335);
    const lightText = Color(0xFFF8CDC7);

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
          child: StreamBuilder<List<Plant>>(
            stream: _plantsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final allPlants = snapshot.data ?? [];
              final plants = _filterPlants(allPlants, _query);
              final highlighted = plants.take(3).toList();

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                children: [
                  _plantsHeader(context),
                  const SizedBox(height: 22),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 4,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 150,
                    ),
                    itemBuilder: (context, index) {
                      final items = [
                        _quickActionCard(
                          title: 'Додати рослину',
                          icon: Icons.add_circle_outline,
                          background: darkCard,
                          foreground: lightText,
                          onTap: _showAddPlantDialog,
                        ),
                        _quickActionCard(
                          title: 'Мій акаунт',
                          icon: Icons.person_outline,
                          background: darkCard,
                          foreground: lightText,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProfileScreen(authService: authService),
                              ),
                            );
                          },
                        ),
                        _quickActionCard(
                          title: 'Усього рослин',
                          icon: Icons.local_florist_outlined,
                          background: Colors.white.withOpacity(0.30),
                          foreground: chive,
                          onTap: () {},
                          trailingText: '${plants.length}',
                        ),
                        _quickActionCard(
                          title: 'Пошук і догляд',
                          icon: Icons.eco_outlined,
                          background: Colors.white.withOpacity(0.30),
                          foreground: chive,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PlantLibraryScreen(),
                              ),
                            );
                          },
                        ),
                      ];

                      return items[index];
                    },
                  ),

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
                          child: const Icon(Icons.spa_outlined, size: 34),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Моя колекція',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Усього рослин у списку: ${plants.length}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Потребують уваги',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),

                  if (highlighted.isEmpty)
                    _sectionCard(
                      child: Text(
                        _query.isEmpty
                            ? 'Поки що немає рослин. Додай першу 🌱'
                            : 'За запитом нічого не знайдено',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  else
                    ...highlighted.map(
                      (plant) => _featuredPlantCard(
                        context: context,
                        plant: plant,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PlantDetailScreen(plant: plant),
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Усі рослини',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '${plants.length}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (plants.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _query.isEmpty
                              ? 'Поки що немає рослин'
                              : 'Нічого не знайдено',
                        ),
                      ),
                    )
                  else
                    ...plants.map(
                      (plant) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.28),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: chive.withOpacity(0.06),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(26),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlantDetailScreen(plant: plant),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                _listPlantImage(plant),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plant.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        plant.species.isEmpty
                                            ? 'Вид не визначено'
                                            : plant.species,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${plant.plantType} • ${plant.minMoisture}%–${plant.maxMoisture}%',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showEditPlantDialog(plant);
                                    } else if (value == 'delete') {
                                      _confirmDelete(plant);
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Редагувати'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Видалити'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: chive,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: 0,
          selectedItemColor: lightText,
          unselectedItemColor: lightText.withOpacity(0.65),
          onTap: (index) {
            if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(authService: authService),
                ),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.local_florist_outlined),
              label: 'Рослини',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Профіль',
            ),
          ],
        ),
      ),
    );
  }
}