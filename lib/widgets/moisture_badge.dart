import 'package:flutter/material.dart';

class MoistureBadge extends StatelessWidget {
  final int percent;
  const MoistureBadge({super.key, required this.percent});

  String get status {
    if (percent < 30) return 'Сухо';
    if (percent < 60) return 'Норма';
    return 'Вологе';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Text('$percent% · $status', style: theme.textTheme.bodyMedium),
    );
  }
}
