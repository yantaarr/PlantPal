import 'package:flutter/material.dart';
import '../data/mock_repository.dart';

class AddWateringScreen extends StatefulWidget {
  final MockRepository repo;
  final String plantId;

  const AddWateringScreen({
    super.key,
    required this.repo,
    required this.plantId,
  });

  @override
  State<AddWateringScreen> createState() => _AddWateringScreenState();
}

class _AddWateringScreenState extends State<AddWateringScreen> {
  final _noteCtrl = TextEditingController(text: 'Полив');

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final note = _noteCtrl.text.trim().isEmpty ? 'Полив' : _noteCtrl.text.trim();

    widget.repo.addWatering(widget.plantId, note);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Додати полив')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Примітка',
                hintText: 'Напр. Полив 250 мл',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.water_drop),
                label: const Text('Зберегти полив'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}