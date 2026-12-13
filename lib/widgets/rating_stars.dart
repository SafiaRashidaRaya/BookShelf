import 'package:flutter/material.dart';

/// Bintang rating 1-5. Jika [onChanged] null, hanya tampilan (read-only).
/// Menekan bintang yang sama dengan rating saat ini akan menghapus rating.
class RatingStars extends StatelessWidget {
  final double? rating;
  final double size;
  final ValueChanged<int?>? onChanged;

  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final current = (rating ?? 0).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < current;
        final icon = Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled ? const Color(0xFFF5B301) : Colors.grey,
        );
        if (onChanged == null) return icon;
        return InkResponse(
          radius: size,
          onTap: () => onChanged!(current == i + 1 ? null : i + 1),
          child: Padding(padding: const EdgeInsets.all(2), child: icon),
        );
      }),
    );
  }
}
