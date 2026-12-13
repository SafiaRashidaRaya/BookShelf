import 'package:flutter/material.dart';

/// Progress bar membaca dengan label persentase.
class ReadingProgressBar extends StatelessWidget {
  final double fraction; // 0.0 - 1.0
  final Color? color;
  final bool showLabel;

  const ReadingProgressBar({
    super.key,
    required this.fraction,
    this.color,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = fraction.clamp(0.0, 1.0);
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              color: color ?? scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 10),
          Text(
            '${(value * 100).round()}%',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
