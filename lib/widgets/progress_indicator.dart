import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Progress bar membaca bergradasi ungu dengan label persentase.
class ReadingProgressBar extends StatelessWidget {
  final double fraction; // 0.0 - 1.0
  final Color? color;
  final bool showLabel;

  /// Dipakai di atas latar gelap/gradasi (bar putih, label putih).
  final bool onDark;

  const ReadingProgressBar({
    super.key,
    required this.fraction,
    this.color,
    this.showLabel = true,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = fraction.clamp(0.0, 1.0);
    final track = onDark
        ? Colors.white.withAlpha(60)
        : scheme.primary.withAlpha(36);
    final fill = onDark
        ? const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(8)),
          )
        : BoxDecoration(
            gradient: color == null
                ? const LinearGradient(
                    colors: [AppTheme.violet, AppTheme.fuchsia],
                  )
                : LinearGradient(colors: [color!, color!]),
            borderRadius: const BorderRadius.all(Radius.circular(8)),
          );
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: track,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value,
              child: Container(decoration: fill),
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 10),
          Text(
            '${(value * 100).round()}%',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              color: onDark ? Colors.white : scheme.primary,
            ),
          ),
        ],
      ],
    );
  }
}
