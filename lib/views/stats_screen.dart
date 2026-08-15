import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/category.dart';
import '../viewmodels/expense_viewmodel.dart';
import '../widgets/chart_widgets.dart';
import '../widgets/common_widgets.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(statsPeriodProvider);
    final expenses = ref.watch(statsExpensesProvider);
    final categoryTotals = ref.watch(categoryTotalsProvider);
    final monthlyTotals = ref.watch(monthlyTotalsProvider);
    final currency = ref.watch(currencyProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final total = expenses.fold(0.0, (s, e) => s + e.amount);
    final monthsCount = _getMonthsCount(period);
    final avgMonthly = monthsCount > 0 ? total / monthsCount : 0.0;

    String topCategory = '';
    double topAmount = 0;
    categoryTotals.forEach((id, amount) {
      if (amount > topAmount) {
        topAmount = amount;
        topCategory = id;
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppTheme.surface : const Color(0xFFF7F7FB),
      appBar: AppBar(title: const Text('Statistiques')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Period Selector ────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppTheme.surfaceLight : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade100,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: StatsPeriod.values.map((p) {
                  final isSelected = p == period;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => ref
                          .read(statsPeriodProvider.notifier)
                          .state = p,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          _periodLabel(p),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : Colors.grey.shade500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // ── Summary Cards ───────────────────────────────────────────────
            if (expenses.isEmpty)
              const EmptyStateWidget(
                title: 'Aucune dépense sur cette période',
                subtitle: 'Sélectionnez une autre période ou\najoutez des dépenses',
                icon: Icons.bar_chart_rounded,
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: AmountCard(
                      label: 'Total période',
                      amount: total,
                      currency: currency,
                      icon: Icons.summarize_rounded,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AmountCard(
                      label: 'Moy. mensuelle',
                      amount: avgMonthly,
                      currency: currency,
                      icon: Icons.trending_up_rounded,
                      color: AppTheme.success,
                    ),
                  ),
                ],
              ),

              if (topCategory.isNotEmpty) ...[
                const SizedBox(height: 12),
                _TopCategoryCard(
                  categoryId: topCategory,
                  amount: topAmount,
                  currency: currency,
                  isDark: isDark,
                ),
              ],

              const SizedBox(height: 28),

              // ── Pie Chart ──────────────────────────────────────────────
              _ChartCard(
                title: 'Répartition par catégorie',
                isDark: isDark,
                child: CategoryPieChart(
                  categoryTotals: categoryTotals,
                  size: 200,
                  showLegend: true,
                ),
              ),

              const SizedBox(height: 16),

              // ── Bar Chart ──────────────────────────────────────────────
              _ChartCard(
                title: 'Dépenses par mois',
                isDark: isDark,
                child: MonthlyBarChart(
                  monthlyTotals: monthlyTotals,
                  currency: currency,
                ),
              ),

              const SizedBox(height: 16),

              // ── Category Breakdown Table ───────────────────────────────
              _ChartCard(
                title: 'Détail par catégorie',
                isDark: isDark,
                child: Column(
                  children: (categoryTotals.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value)))
                      .map((entry) {
                    final cat = DefaultCategories.getById(entry.key);
                    final pct = total > 0 ? entry.value / total : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: cat.color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(cat.icon,
                                    color: cat.color, size: 16),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  cat.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                Formatters.formatAmount(entry.value,
                                    currency: currency),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const SizedBox(width: 42),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 5,
                                    backgroundColor: isDark
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : Colors.grey.shade200,
                                    valueColor:
                                        AlwaysStoppedAnimation(cat.color),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${(pct * 100).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ],
        ),
      ),
    );
  }

  int _getMonthsCount(StatsPeriod period) {
    switch (period) {
      case StatsPeriod.thisMonth:
        return 1;
      case StatsPeriod.threeMonths:
        return 3;
      case StatsPeriod.sixMonths:
        return 6;
      case StatsPeriod.thisYear:
        return DateTime.now().month;
    }
  }

  String _periodLabel(StatsPeriod period) {
    switch (period) {
      case StatsPeriod.thisMonth:
        return 'Ce mois';
      case StatsPeriod.threeMonths:
        return '3 mois';
      case StatsPeriod.sixMonths:
        return '6 mois';
      case StatsPeriod.thisYear:
        return 'Cette année';
    }
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isDark;

  const _ChartCard({
    required this.title,
    required this.child,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceLight : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade100,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _TopCategoryCard extends StatelessWidget {
  final String categoryId;
  final double amount;
  final String currency;
  final bool isDark;

  const _TopCategoryCard({
    required this.categoryId,
    required this.amount,
    required this.currency,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cat = DefaultCategories.getById(categoryId);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cat.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cat.color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cat.color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(cat.icon, color: cat.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Catégorie la plus dépensière',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  cat.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Text(
            Formatters.formatAmount(amount, currency: currency),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: cat.color,
            ),
          ),
        ],
      ),
    );
  }
}
