import 'package:flutter/material.dart';
import '../data/mock_repository.dart';

class AddPlantScreen extends StatefulWidget {
  final MockRepository repo;
  const AddPlantScreen({super.key, required this.repo});

  @override
  State<AddPlantScreen> createState() => _AddPlantScreenState();
}

class _AddPlantScreenState extends State<AddPlantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _speciesCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _speciesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    widget.repo.addPlant(
      name: _nameCtrl.text.trim(),
      species: _speciesCtrl.text.trim(),
    );

    Navigator.pop(context, true); // повертаємо “true”, що додали
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Додати рослину')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Назва (як ти назвала рослину)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Вкажи назву';
                  if (v.trim().length < 2) return 'Занадто коротко';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _speciesCtrl,
                decoration: const InputDecoration(
                  labelText: "Вид (необов'язково)",
                  hintText: "Напр. Monstera deliciosa",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check),
                  label: const Text('Зберегти'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
