import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../viewmodels/expense_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/chart_widgets.dart';
import 'add_expense_screen.dart';


class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(currentMonthTotalProvider);
    final budget = ref.watch(monthlyBudgetProvider);
    final currency = ref.watch(currencyProvider);
    final recentExpenses = ref.watch(currentMonthExpensesProvider);
    final categoryTotals = ref.watch(dashboardCategoryTotalsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final last5 = recentExpenses.take(5).toList();
    final budgetPct = budget > 0 ? (total / budget).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.surface : const Color(0xFFF7F7FB),
      body: CustomScrollView(
        slivers: [
          // ── Hero Header ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: const [
                    AppTheme.primaryDark,
                    AppTheme.primary,
                    AppTheme.secondary,
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dépenses du mois',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                Formatters.formatMonthYear(DateTime.now()),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        Formatters.formatAmount(total, currency: currency),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (budget > 0) ...[
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Budget : ${Formatters.formatAmount(budget, currency: currency)}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${(budgetPct * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: budgetPct >= 0.9
                                    ? AppTheme.warning
                                    : Colors.white.withValues(alpha: 0.75),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: budgetPct,
                            minHeight: 8,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              budgetPct >= 0.9
                                  ? AppTheme.warning
                                  : Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Reste : ${Formatters.formatAmount((budget - total).clamp(0, double.infinity), currency: currency)}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Pie Chart ──────────────────────────────────────────
                  if (categoryTotals.isNotEmpty) ...[
                    const SectionHeader(title: 'Répartition par catégorie'),
                    const SizedBox(height: 16),
                    Container(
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
                      child: CompactPieChart(categoryTotals: categoryTotals),
                    ),
                    const SizedBox(height: 28),
                  ],

                  // ── Recent Expenses ────────────────────────────────────
                  SectionHeader(
                    title: 'Dernières dépenses',
                    trailing: recentExpenses.length > 5 ? 'Voir tout' : null,
                    onTrailingTap: () {
                      ref.read(currentTabIndexProvider.notifier).state = 1;
                    },
                  ),
                  const SizedBox(height: 16),

                  if (last5.isEmpty)
                    EmptyStateWidget(
                      title: 'Aucune dépense ce mois',
                      subtitle:
                          'Commencez à suivre vos dépenses en appuyant sur le bouton +',
                      icon: Icons.receipt_long_outlined,
                      action: ElevatedButton.icon(
                        onPressed: () => _openAddExpense(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter une dépense'),
                      ),
                    )
                  else
                    Column(
                      children: last5
                          .map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: ExpenseTile(
                                  expense: e,
                                  currency: currency,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => AddExpenseScreen(
                                            existingExpense: e),
                                      ),
                                    );
                                  },
                                  onDelete: () {
                                    ref
                                        .read(expenseListProvider.notifier)
                                        .deleteExpense(e.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            const Text('Dépense supprimée'),
                                        action: SnackBarAction(
                                          label: 'Annuler',
                                          textColor: AppTheme.primaryLight,
                                          onPressed: () => ref
                                              .read(expenseListProvider.notifier)
                                              .addExpense(e),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ))
                          .toList(),
                    ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openAddExpense(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AddExpenseScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
      ),
    );
  }
}
