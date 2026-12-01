import '../models/reading.dart';
import '../models/watering_event.dart';
import '../models/risk_result.dart';

class RiskService {
  static RiskResult analyze({
    required List<Reading> readings,
    required List<WateringEvent> waterings,
  }) {
    int score = 0;
    final reasons = <String>[];

    if (readings.isEmpty) {
      return RiskResult(
        score: 50,
        level: 'Середній',
        reasons: ['Немає даних про вологість'],
      );
    }

    final latest = readings.first.soilMoisturePercent;

    // 1. Поточна вологість
    if (latest < 25) {
      score += 40;
      reasons.add('Критично низька вологість ґрунту');
    } else if (latest < 35) {
      score += 25;
      reasons.add('Низька вологість ґрунту');
    } else if (latest > 85) {
      score += 25;
      reasons.add('Надмірна вологість ґрунту');
    } else if (latest > 70) {
      score += 10;
      reasons.add('Ґрунт занадто вологий');
    }

    // 2. Динаміка останніх вимірів
    if (readings.length >= 3) {
      final r1 = readings[0].soilMoisturePercent;
      final r2 = readings[1].soilMoisturePercent;
      final r3 = readings[2].soilMoisturePercent;

      if (r1 < r2 && r2 < r3) {
        score += 15;
        reasons.add('Вологість стабільно знижується');
      }
    }

    // 3. Давність останнього поливу
    if (waterings.isNotEmpty) {
      final lastWatering = waterings.first.timestamp;
      final daysSinceWatering =
          DateTime.now().difference(lastWatering).inDays;

      if (daysSinceWatering >= 7) {
        score += 25;
        reasons.add('Рослину давно не поливали');
      } else if (daysSinceWatering >= 4) {
        score += 10;
        reasons.add('Полив був кілька днів тому');
      }
    } else {
      score += 15;
      reasons.add('Немає записів про полив');
    }

    // Обмежимо score до 100
    if (score > 100) score = 100;

    String level;
    if (score < 30) {
      level = 'Низький';
    } else if (score < 60) {
      level = 'Середній';
    } else {
      level = 'Високий';
    }

    if (reasons.isEmpty) {
      reasons.add('Стан рослини стабільний');
    }

    return RiskResult(
      score: score,
      level: level,
      reasons: reasons,
    );
  }
}