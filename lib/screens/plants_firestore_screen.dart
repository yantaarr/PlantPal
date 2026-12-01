import 'package:flutter/material.dart';
import '../models/plant.dart';
import '../services/firestore_service.dart';

class PlantsFirestoreScreen extends StatefulWidget {
  const PlantsFirestoreScreen({super.key});

  @override
  State<PlantsFirestoreScreen> createState() => _PlantsFirestoreScreenState();
}

class _PlantsFirestoreScreenState extends State<PlantsFirestoreScreen> {
  final firestoreService = FirestoreService();

  Future<void> _showAddPlantDialog() async {
    final nameCtrl = TextEditingController();
    final speciesCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Додати рослину'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Назва'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: speciesCtrl,
              decoration: const InputDecoration(labelText: 'Вид'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () async {
              await firestoreService.addPlant(
                name: nameCtrl.text.trim(),
                species: speciesCtrl.text.trim(),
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

  Future<void> _showEditPlantDialog(Plant plant) async {
    final nameCtrl = TextEditingController(text: plant.name);
    final speciesCtrl = TextEditingController(text: plant.species);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Редагувати рослину'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Назва'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: speciesCtrl,
              decoration: const InputDecoration(labelText: 'Вид'),
            ),
          ],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої рослини (Firestore)'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPlantDialog,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Plant>>(
        stream: firestoreService.getPlants(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final plants = snapshot.data ?? [];

          if (plants.isEmpty) {
            return const Center(
              child: Text('Поки що немає рослин'),
            );
          }

          return ListView.builder(
            itemCount: plants.length,
            itemBuilder: (context, i) {
              final plant = plants[i];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      plant.name.isNotEmpty
                          ? plant.name[0].toUpperCase()
                          : '?',
                    ),
                  ),
                  title: Text(plant.name),
                  subtitle: Text(
                    plant.species.isEmpty ? 'Вид не визначено' : plant.species,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditPlantDialog(plant),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(plant),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}