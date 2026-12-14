import 'package:flutter/material.dart';

import '../models/book.dart';
import '../utils/constants.dart';

/// Warna & ikon untuk setiap status membaca.
class StatusStyle {
  static Color color(ReadingStatus s) {
    switch (s) {
      case ReadingStatus.wantToRead:
        return const Color(0xFFF59E0B);
      case ReadingStatus.reading:
        return const Color(0xFF7C3AED);
      case ReadingStatus.completed:
        return const Color(0xFF10B981);
      case ReadingStatus.dropped:
        return const Color(0xFFEC4899);
    }
  }

  static IconData icon(ReadingStatus s) {
    switch (s) {
      case ReadingStatus.wantToRead:
        return Icons.bookmark_add_outlined;
      case ReadingStatus.reading:
        return Icons.auto_stories_outlined;
      case ReadingStatus.completed:
        return Icons.check_circle_outline;
      case ReadingStatus.dropped:
        return Icons.pause_circle_outline;
    }
  }
}

class StatusChip extends StatelessWidget {
  final ReadingStatus status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = StatusStyle.color(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: alpha(c, 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(StatusStyle.icon(status), size: 14, color: c),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: c,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
