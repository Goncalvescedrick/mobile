import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/category.dart';
import '../core/formatters.dart';
import '../core/theme.dart';

// ─── Pie Chart for category breakdown ────────────────────────────────────────
class CategoryPieChart extends StatefulWidget {
  final Map<String, double> categoryTotals;
  final double size;
  final bool showLegend;

  const CategoryPieChart({
    super.key,
    required this.categoryTotals,
    this.size = 180,
    this.showLegend = true,
  });

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.categoryTotals.isEmpty) {
      return SizedBox(
        height: widget.size,
        child: const Center(
          child: Text(
            'Aucune donnée',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final sorted = widget.categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(5).toList();
    final total = top.fold(0.0, (s, e) => s + e.value);

    final sections = top.asMap().entries.map((entry) {
      final i = entry.key;
      final mapEntry = entry.value;
      final cat = DefaultCategories.getById(mapEntry.key);
      final isTouched = i == _touchedIndex;
      final pct = total > 0 ? (mapEntry.value / total * 100) : 0.0;

      return PieChartSectionData(
        value: mapEntry.value,
        color: cat.color,
        radius: isTouched ? 64 : 54,
        title: isTouched ? '${pct.toStringAsFixed(0)}%' : '',
        titleStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        showTitle: isTouched,
      );
    }).toList();

    return Column(
      children: [
        SizedBox(
          height: widget.size,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: widget.size * 0.22,
              sectionsSpace: 3,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response?.touchedSection == null) {
                      _touchedIndex = -1;
                      return;
                    }
                    _touchedIndex =
                        response!.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
            ),
          ),
        ),
        if (widget.showLegend) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: top.map((entry) {
              final cat = DefaultCategories.getById(entry.key);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: cat.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat.name,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

// ─── Monthly Bar Chart ────────────────────────────────────────────────────────
class MonthlyBarChart extends StatelessWidget {
  final Map<DateTime, double> monthlyTotals;
  final String currency;

  const MonthlyBarChart({
    super.key,
    required this.monthlyTotals,
    this.currency = 'FCFA',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (monthlyTotals.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('Aucune donnée', style: TextStyle(color: Colors.grey))),
      );
    }

    final sorted = monthlyTotals.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final maxVal = sorted.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    final groups = sorted.asMap().entries.map((entry) {
      final i = entry.key;
      final val = entry.value.value;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: val,
            color: AppTheme.primary,
            width: 28,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            gradient: const LinearGradient(
              colors: [AppTheme.primaryLight, AppTheme.primary],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ],
      );
    }).toList();

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: maxVal * 1.2,
          barGroups: groups,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.grey.shade200,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= sorted.length) {
                    return const SizedBox.shrink();
                  }
                  final date = sorted[idx].key;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      Formatters.formatMonthYear(date)
                          .substring(0, 3)
                          .toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  Formatters.formatAmount(rod.toY, currency: currency),
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Compact Pie for Dashboard ────────────────────────────────────────────────
class CompactPieChart extends StatelessWidget {
  final Map<String, double> categoryTotals;

  const CompactPieChart({super.key, required this.categoryTotals});

  @override
  Widget build(BuildContext context) {
    if (categoryTotals.isEmpty) {
      return const SizedBox(height: 100);
    }

    final sorted = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top3 = sorted.take(3).toList();

    final sections = top3.map((entry) {
      final cat = DefaultCategories.getById(entry.key);
      return PieChartSectionData(
        value: entry.value,
        color: cat.color,
        radius: 40,
        title: '',
      );
    }).toList();

    return Row(
      children: [
        SizedBox(
          width: 90,
          height: 90,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 22,
              sectionsSpace: 2,
              pieTouchData: PieTouchData(enabled: false),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: top3.map((entry) {
              final cat = DefaultCategories.getById(entry.key);
              final total =
                  categoryTotals.values.fold(0.0, (s, v) => s + v);
              final pct = total > 0 ? entry.value / total * 100 : 0.0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: cat.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cat.name,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${pct.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: cat.color,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
