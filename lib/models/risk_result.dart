class RiskResult {
  final int score;
  final String level;
  final List<String> reasons;

  RiskResult({
    required this.score,
    required this.level,
    required this.reasons,
  });
}