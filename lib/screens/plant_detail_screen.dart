import 'dart:typed_data';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../models/plant.dart';
import '../models/sensor_data.dart';
import '../models/watering_event.dart';
import '../services/firestore_service.dart';
import '../services/realtime_sensor_service.dart';
import '../services/risk_service.dart';
import '../widgets/moisture_badge.dart';

class PlantDetailScreen extends StatefulWidget {
  final Plant plant;

  const PlantDetailScreen({
    super.key,
    required this.plant,
  });

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  final firestoreService = FirestoreService();
  final sensorService = RealtimeSensorService();

  static const Color chive = Color(0xFF4A5335);
  static const Color blush = Color(0xFFF8CDC7);
  static const Color pale = Color(0xFFF9E7E3);

  Future<void> _requestSensorRefresh() async {
    try {
      await sensorService.requestRefresh('plant_1');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Запит на оновлення показників надіслано'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не вдалося оновити показники: $e'),
        ),
      );
    }
  }

  Future<void> _openAddWatering(String plantId) async {
    final noteCtrl = TextEditingController(text: 'Полив');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Додати полив'),
        content: TextField(
          controller: noteCtrl,
          decoration: const InputDecoration(
            labelText: 'Примітка',
            hintText: 'Напр. Полив 250 мл',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () async {
              await firestoreService.addWatering(
                plantId: plantId,
                note: noteCtrl.text.trim().isEmpty
                    ? 'Полив'
                    : noteCtrl.text.trim(),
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

  Future<void> _openEdit(Plant plant) async {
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
              const SizedBox(height: 8),
              TextField(
                controller: speciesCtrl,
                decoration: const InputDecoration(labelText: 'Вид'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: typeCtrl,
                decoration: const InputDecoration(labelText: 'Тип рослини'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: minCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Мінімальна вологість (%)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: maxCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Максимальна вологість (%)',
                ),
              ),
              const SizedBox(height: 8),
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

  Future<void> _changePlantImage(Plant plant) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    try {
      final Uint8List bytes = await picked.readAsBytes();

      await firestoreService.updatePlantImage(
        plantId: plant.id,
        imageBytes: bytes,
        fileName: picked.name,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Фото рослини оновлено'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Помилка завантаження фото: $e'),
        ),
      );
    }
  }

  Widget _glassCard({required Widget child, EdgeInsets? padding}) {
    return Container(
      padding: padding ?? const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: Colors.white.withOpacity(0.25),
        border: Border.all(
          color: Colors.white.withOpacity(0.40),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: chive.withOpacity(0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _softIcon(IconData icon) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: chive.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: chive),
    );
  }

  Widget _statChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.28),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: chive.withOpacity(0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: chive),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }

  Widget _plantPhoto(Plant plant) {
    return GestureDetector(
      onTap: () => _changePlantImage(plant),
      child: Hero(
        tag: 'plant_${plant.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            width: 92,
            height: 92,
            child: plant.imageUrl != null && plant.imageUrl!.isNotEmpty
                ? Image.network(
                    plant.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _plantPlaceholder(plant);
                    },
                  )
                : _plantPlaceholder(plant),
          ),
        ),
      ),
    );
  }

  Widget _plantPlaceholder(Plant plant) {
    return Container(
      color: chive.withOpacity(0.10),
      child: Center(
        child: Text(
          plant.name.isNotEmpty ? plant.name[0].toUpperCase() : '?',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: chive,
          ),
        ),
      ),
    );
  }

  Widget _topOverviewCard({
    required Plant plant,
    required int? latest,
    required int sensorHistoryCount,
    required List<WateringEvent> waterings,
  }) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _plantPhoto(plant),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Поточний стан',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    if (latest != null)
                      MoistureBadge(percent: latest)
                    else
                      const Text('Ще немає вимірів. Онови дані.'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Профіль рослини',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _statChip(
                icon: Icons.category_outlined,
                label: plant.plantType,
              ),
              _statChip(
                icon: Icons.opacity_outlined,
                label: '${plant.minMoisture}% - ${plant.maxMoisture}%',
              ),
              _statChip(
                icon: Icons.show_chart,
                label: '$sensorHistoryCount вимірів',
              ),
              _statChip(
                icon: Icons.water_drop_outlined,
                label: '${waterings.length} поливів',
              ),
            ],
          ),
          if (plant.careNote.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              plant.careNote,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }

  Widget _sensorTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: chive, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: chive,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: chive,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorCard(SensorData? data) {
    final lightLabel = data?.lightStatus == null
        ? 'Немає даних'
        : data!.lightStatus == 'BRIGHT'
            ? 'Світло'
            : 'Темно';

    final updatedText = data?.updatedDateTime == null
        ? 'Останнє оновлення: немає даних'
        : 'Останнє оновлення: ${DateFormat('dd.MM HH:mm').format(data!.updatedDateTime!)}';

    final statusText = data == null
        ? 'Очікується перший вимір'
        : data.isStale
            ? 'Дані можуть бути застарілими'
            : 'Дані актуальні';

    final statusColor = data == null
        ? Colors.grey
        : data.isStale
            ? Colors.orange
            : Colors.green;

    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Поточні показники сенсорів',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Text(updatedText),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _sensorTile(
            icon: Icons.water_drop_outlined,
            title: 'Вологість ґрунту',
            value: data?.soilMoisturePercent == null
                ? 'Немає даних'
                : '${data!.soilMoisturePercent}%',
          ),
          _sensorTile(
            icon: Icons.thermostat_outlined,
            title: 'Температура',
            value: data?.temperature == null
                ? 'Немає даних'
                : '${data!.temperature!.toStringAsFixed(1)} °C',
          ),
          _sensorTile(
            icon: Icons.water_outlined,
            title: 'Вологість повітря',
            value: data?.airHumidity == null
                ? 'Немає даних'
                : '${data!.airHumidity!.toStringAsFixed(1)}%',
          ),
          _sensorTile(
            icon: Icons.wb_sunny_outlined,
            title: 'Освітлення',
            value: lightLabel,
          ),
          _sensorTile(
            icon: Icons.sensors_outlined,
            title: 'Сире значення ґрунту',
            value: data?.soilRaw == null ? 'Немає даних' : '${data!.soilRaw}',
          ),
        ],
      ),
    );
  }

  Widget _buildSensorChart(List<SensorData> sensorHistory) {
    final data = sensorHistory
        .where((r) => r.soilMoisturePercent != null && r.updatedDateTime != null)
        .take(7)
        .toList()
        .reversed
        .toList();

    if (data.isEmpty) {
      return const Text('Немає даних для графіка');
    }

    return SizedBox(
      height: 230,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 100,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 20,
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 20,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}',
                    style: const TextStyle(fontSize: 11),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }

                  final dt = data[index].updatedDateTime!;
                  final label =
                      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      label,
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          rangeAnnotations: RangeAnnotations(
            horizontalRangeAnnotations: [
              HorizontalRangeAnnotation(
                y1: 0,
                y2: 30,
                color: Colors.red.withOpacity(0.06),
              ),
              HorizontalRangeAnnotation(
                y1: 30,
                y2: 70,
                color: Colors.green.withOpacity(0.06),
              ),
              HorizontalRangeAnnotation(
                y1: 70,
                y2: 100,
                color: Colors.blue.withOpacity(0.06),
              ),
            ],
          ),
          lineBarsData: [
            LineChartBarData(
              spots: data.asMap().entries.map((e) {
                return FlSpot(
                  e.key.toDouble(),
                  e.value.soilMoisturePercent!.toDouble(),
                );
              }).toList(),
              isCurved: true,
              barWidth: 4,
              color: chive,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: chive.withOpacity(0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendation(int? latest) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Рекомендація',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Text(
            latest == null
                ? 'Поки що немає даних для формування рекомендації.'
                : latest < 30
                    ? 'Ґрунт сухий, пора полити рослину.'
                    : latest < 60
                        ? 'Рівень вологості нормальний.'
                        : 'Ґрунт достатньо вологий.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildRiskCard(List<SensorData> sensorHistory, List<WateringEvent> waterings) {
    final latest = sensorHistory.isNotEmpty
        ? sensorHistory.first.soilMoisturePercent
        : null;

    String level = 'Низький';
    int score = 20;
    final reasons = <String>[];

    if (latest == null) {
      level = 'Середній';
      score = 50;
      reasons.add('Поки що немає достатньо даних із сенсорів.');
    } else if (latest < 30) {
      level = 'Високий';
      score = 80;
      reasons.add('Критично низька вологість ґрунту.');
    } else if (latest > 70) {
      level = 'Середній';
      score = 55;
      reasons.add('Ґрунт занадто вологий.');
    } else {
      reasons.add('Вологість ґрунту в межах норми.');
    }

    if (waterings.isEmpty) {
      if (score < 60) score += 10;
      reasons.add('Немає записів про полив.');
    }

    final color = level == 'Низький'
        ? Colors.green
        : level == 'Середній'
            ? Colors.orange
            : Colors.red;

    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Індекс ризику рослини',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(
            '$level ризик ($score/100)',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 12),
          ...reasons.map(
            (reason) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('• $reason'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(List<SensorData> sensorHistory) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Історія показників',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          if (sensorHistory.isEmpty)
            const Text('Поки що немає вимірів.')
          else
            ...sensorHistory.take(8).map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        _softIcon(Icons.show_chart),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.soilMoisturePercent == null
                                    ? 'Немає даних'
                                    : '${r.soilMoisturePercent}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                r.updatedDateTime == null
                                    ? 'Час невідомий'
                                    : DateFormat('dd.MM HH:mm:ss')
                                        .format(r.updatedDateTime!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildWateringCard(List<WateringEvent> waterings) {
    final df = DateFormat('dd.MM HH:mm:ss');

    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Календар поливу',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          if (waterings.isEmpty)
            const Text('Поки що немає поливів.')
          else
            ...waterings.take(8).map(
                  (w) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        _softIcon(Icons.water_drop_outlined),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.note.isEmpty ? 'Полив' : w.note,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(df.format(w.timestamp)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Plant?>(
      stream: firestoreService.getPlant(widget.plant.id),
      builder: (context, plantSnapshot) {
        final plant = plantSnapshot.data;

        if (plantSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (plant == null) {
          return const Scaffold(
            body: Center(child: Text('Рослину не знайдено')),
          );
        }

        return Scaffold(
          extendBody: true,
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
              child: StreamBuilder<List<WateringEvent>>(
                stream: firestoreService.getWaterings(plant.id),
                builder: (context, wateringsSnapshot) {
                  final waterings = wateringsSnapshot.data ?? [];

                  return StreamBuilder<SensorData?>(
                    stream: sensorService.watchLatestData('plant_1'),
                    builder: (context, sensorSnapshot) {
                      final sensorData = sensorSnapshot.data;

                      return StreamBuilder<List<SensorData>>(
                        stream: sensorService.watchSensorHistory('plant_1'),
                        builder: (context, historySnapshot) {
                          final sensorHistory = historySnapshot.data ?? [];
                          final latest = sensorData?.soilMoisturePercent ??
                              (sensorHistory.isNotEmpty
                                  ? sensorHistory.first.soilMoisturePercent
                                  : null);

                          return ListView(
                            padding:
                                const EdgeInsets.fromLTRB(18, 12, 18, 130),
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(Icons.arrow_back_ios_new),
                                  ),
                                  Expanded(
                                    child: Text(
                                      plant.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: chive,
                                          ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _openEdit(plant),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                ],
                              ),
                              Text(
                                plant.species.isEmpty
                                    ? 'Вид не визначено'
                                    : plant.species,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 18),
                              _topOverviewCard(
                                plant: plant,
                                latest: latest,
                                sensorHistoryCount: sensorHistory.length,
                                waterings: waterings,
                              ),
                              const SizedBox(height: 20),
                              _buildSensorCard(sensorData),
                              const SizedBox(height: 20),
                              _buildRecommendation(latest),
                              const SizedBox(height: 20),
                              _buildRiskCard(sensorHistory, waterings),
                              const SizedBox(height: 20),
                              _glassCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Графік вологості',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildSensorChart(sensorHistory),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 8,
                                      children: [
                                        _legendItem('Сухо', Colors.red),
                                        _legendItem('Норма', Colors.green),
                                        _legendItem('Вологе', Colors.blue),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildHistoryCard(sensorHistory),
                              const SizedBox(height: 20),
                              _buildWateringCard(waterings),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.extended(
                heroTag: 'esp32',
                onPressed: _requestSensorRefresh,
                backgroundColor: chive,
                foregroundColor: pale,
                icon: const Icon(Icons.sync),
                label: const Text('Оновити'),
              ),
              const SizedBox(height: 12),
              FloatingActionButton.extended(
                heroTag: 'watering',
                onPressed: () => _openAddWatering(plant.id),
                backgroundColor: chive,
                foregroundColor: pale,
                icon: const Icon(Icons.water_drop),
                label: const Text('Додати полив'),
              ),
            ],
          ),
        );
      },
    );
  }
}