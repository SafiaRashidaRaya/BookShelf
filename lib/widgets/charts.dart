import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/book.dart';
import '../models/reading_stats.dart';
import 'status_chip.dart';

/// Diagram lingkaran: komposisi buku berdasarkan status.
class StatusPieChart extends StatelessWidget {
  final ReadingStats stats;
  final double height;
  const StatusPieChart({super.key, required this.stats, this.height = 170});

  @override
  Widget build(BuildContext context) {
    if (stats.totalBooks == 0) {
      return SizedBox(
        height: 80,
        child: Center(
          child: Text(
            'Belum ada data untuk ditampilkan.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
    }
    final sections = <PieChartSectionData>[];
    for (final s in ReadingStatus.values) {
      final n = stats.countOf(s);
      if (n == 0) continue;
      sections.add(
        PieChartSectionData(
          value: n.toDouble(),
          color: StatusStyle.color(s),
          title: '$n',
          radius: 46,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      );
    }
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 34,
                sectionsSpace: 3,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in ReadingStatus.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: StatusStyle.color(s),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${s.label} (${stats.countOf(s)})',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Diagram batang generik (label -> jumlah).
class SimpleBarChart extends StatelessWidget {
  final List<MapEntry<String, int>> data;
  final Color color;
  final double height;

  const SimpleBarChart({
    super.key,
    required this.data,
    required this.color,
    this.height = 190,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: 80,
        child: Center(
          child: Text(
            'Belum ada data untuk ditampilkan.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
    }
    final maxVal = data.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: (maxVal + 1).toDouble(),
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            topTitles: hidden,
            rightTitles: hidden,
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                interval: 1,
                getTitlesWidget: (v, meta) => v == v.roundToDouble()
                    ? Text(
                        v.toInt().toString(),
                        style: Theme.of(context).textTheme.bodySmall,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= data.length) return const SizedBox.shrink();
                  final label = data[i].key;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      label.length > 8 ? '${label.substring(0, 7)}…' : label,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < data.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: data[i].value.toDouble(),
                    color: color,
                    width: 18,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
