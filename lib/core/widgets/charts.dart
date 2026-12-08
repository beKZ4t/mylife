import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/dates.dart';

/// Точка временного ряда.
class SeriesPoint {
  const SeriesPoint(this.date, this.value);
  final DateTime date;
  final double value;
}

/// Минималистичный линейный график по датам.
class TimeLineChart extends StatelessWidget {
  const TimeLineChart({
    super.key,
    required this.points,
    this.height = 180,
    this.format,
    this.color,
    this.minZero = false,
  });

  final List<SeriesPoint> points;
  final double height;
  final String Function(double)? format;
  final Color? color;
  final bool minZero;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final c = color ?? p.primary;
    if (points.length < 2) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            points.isEmpty ? 'Нет данных для графика' : 'Нужно минимум 2 записи',
            style: TextStyle(color: p.textSecondary),
          ),
        ),
      );
    }
    final base = points.first.date;
    final spots = [
      for (final pt in points)
        FlSpot(pt.date.difference(base).inHours / 24, pt.value)
    ];
    var minY = points.map((e) => e.value).reduce((a, b) => a < b ? a : b);
    var maxY = points.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY).abs() * 0.15 + (maxY == minY ? 1 : 0);
    minY = minZero ? 0 : minY - pad;
    maxY = maxY + pad;
    final fmt = format ?? (v) => v.toStringAsFixed(0);

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: p.divider.withValues(alpha: 0.6), strokeWidth: 0.6),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 52,
                getTitlesWidget: (v, meta) {
                  if (v == meta.min || v == meta.max) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(fmt(v),
                        style: TextStyle(color: p.textSecondary, fontSize: 10)),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: (spots.last.x / 3).clamp(1, double.infinity),
                getTitlesWidget: (v, meta) {
                  final d = base.add(Duration(hours: (v * 24).round()));
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(Dates.short(d),
                        style: TextStyle(color: p.textSecondary, fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => p.surface,
              getTooltipItems: (items) => [
                for (final i in items)
                  LineTooltipItem(
                    '${fmt(i.y)}\n${Dates.short(base.add(Duration(hours: (i.x * 24).round())))}',
                    TextStyle(color: p.text, fontSize: 12),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.25,
              preventCurveOverShooting: true,
              color: c,
              barWidth: 2.5,
              dotData: FlDotData(show: points.length <= 12),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.withValues(alpha: 0.25), c.withValues(alpha: 0)],
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 400),
      ),
    );
  }
}

class BarItem {
  const BarItem(this.label, this.values);
  final String label;

  /// Несколько значений — сгруппированные столбцы (например, доход/расход).
  final List<double> values;
}

class GroupedBarChart extends StatelessWidget {
  const GroupedBarChart({
    super.key,
    required this.items,
    required this.colors,
    this.height = 180,
    this.format,
  });

  final List<BarItem> items;
  final List<Color> colors;
  final double height;
  final String Function(double)? format;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    if (items.isEmpty) {
      return SizedBox(
          height: height,
          child: Center(
              child: Text('Нет данных', style: TextStyle(color: p.textSecondary))));
    }
    final fmt = format ?? (v) => v.toStringAsFixed(0);
    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: p.divider.withValues(alpha: 0.6), strokeWidth: 0.6),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 52,
                getTitlesWidget: (v, meta) => v == meta.max
                    ? const SizedBox.shrink()
                    : SideTitleWidget(
                        meta: meta,
                        child: Text(fmt(v),
                            style: TextStyle(color: p.textSecondary, fontSize: 10))),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= items.length) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(items[i].label,
                        style: TextStyle(color: p.textSecondary, fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => p.surface,
              getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
                  fmt(rod.toY), TextStyle(color: p.text, fontSize: 12)),
            ),
          ),
          barGroups: [
            for (var i = 0; i < items.length; i++)
              BarChartGroupData(
                x: i,
                barsSpace: 3,
                barRods: [
                  for (var j = 0; j < items[i].values.length; j++)
                    BarChartRodData(
                      toY: items[i].values[j],
                      color: colors[j % colors.length],
                      width: items[i].values.length > 1 ? 7 : 14,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class DonutSlice {
  const DonutSlice(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}

class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.slices, this.size = 160, this.center});
  final List<DonutSlice> slices;
  final double size;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final total = slices.fold<double>(0, (a, s) => a + s.value);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: size * 0.33,
              startDegreeOffset: -90,
              sections: total <= 0
                  ? [
                      PieChartSectionData(
                          value: 1, color: p.divider, radius: size * 0.12, showTitle: false)
                    ]
                  : [
                      for (final s in slices)
                        PieChartSectionData(
                            value: s.value,
                            color: s.color,
                            radius: size * 0.12,
                            showTitle: false),
                    ],
            ),
          ),
          ?center,
        ],
      ),
    );
  }
}

/// Легенда к диаграммам.
class ChartLegend extends StatelessWidget {
  const ChartLegend(this.items, {super.key});
  final List<(String, Color, String?)> items;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      children: [
        for (final i in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: i.$2, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(i.$1,
                        style: TextStyle(color: p.text, fontSize: 13),
                        overflow: TextOverflow.ellipsis)),
                if (i.$3 != null)
                  Text(i.$3!, style: TextStyle(color: p.textSecondary, fontSize: 13)),
              ],
            ),
          ),
      ],
    );
  }
}
