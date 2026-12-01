class SensorData {
  final double? temperature;
  final double? airHumidity;
  final int? lightRaw;
  final String? lightStatus;
  final int? soilRaw;
  final int? soilMoisturePercent;
  final int? updatedAt;

  SensorData({
    this.temperature,
    this.airHumidity,
    this.lightRaw,
    this.lightStatus,
    this.soilRaw,
    this.soilMoisturePercent,
    this.updatedAt,
  });

  factory SensorData.fromMap(Map<dynamic, dynamic> map) {
    return SensorData(
      temperature: map['temperature'] == null
          ? null
          : (map['temperature'] as num).toDouble(),
      airHumidity: map['airHumidity'] == null
          ? null
          : (map['airHumidity'] as num).toDouble(),
      lightRaw: map['lightRaw'] as int?,
      lightStatus: map['lightStatus'] as String?,
      soilRaw: map['soilRaw'] as int?,
      soilMoisturePercent: map['soilMoisturePercent'] as int?,
      updatedAt: map['updatedAt'] as int?,
    );
  }

  DateTime? get updatedDateTime {
    if (updatedAt == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(updatedAt!);
  }

  bool get isStale {
    final dt = updatedDateTime;
    if (dt == null) return true;

    return DateTime.now().difference(dt).inMinutes > 40;
  }
}