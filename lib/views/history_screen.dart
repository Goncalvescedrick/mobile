import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../viewmodels/expense_viewmodel.dart';
import '../widgets/common_widgets.dart';
import 'add_expense_screen.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final selectedFilter = ref.watch(selectedCategoryFilterProvider);
    final searchQuery = ref.watch(searchQueryFilterProvider);
    final expenses = ref.watch(filteredExpensesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Group by date
    final Map<String, List<Expense>> grouped = {};
    for (final e in expenses) {
      final key = Formatters.formatGroupDate(e.date);
      grouped.putIfAbsent(key, () => []).add(e);
    }

    final hasActiveFilter = selectedFilter != null || searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.surface : const Color(0xFFF7F7FB),
      appBar: AppBar(
        title: const Text('Historique'),
        actions: [
          if (expenses.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${expenses.length} dépense${expenses.length > 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Search Field ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) =>
                  ref.read(searchQueryFilterProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: 'Rechercher par titre ou note…',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () => ref
                            .read(searchQueryFilterProvider.notifier)
                            .state = '',
                      )
                    : null,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // ── Category Filter Chips ────────────────────────────────────────
          _CategoryFilterBar(
            selected: selectedFilter,
            onSelect: (id) => ref
                .read(selectedCategoryFilterProvider.notifier)
                .state = id,
          ),

          // ── Expense List ─────────────────────────────────────────────────
          Expanded(
            child: expenses.isEmpty
                ? EmptyStateWidget(
                    title: hasActiveFilter
                        ? 'Aucun résultat trouvé'
                        : 'Aucune dépense enregistrée',
                    subtitle: hasActiveFilter
                        ? 'Essayez de modifier votre recherche ou de réinitialiser les filtres'
                        : 'Commencez à enregistrer vos dépenses\npour les voir ici',
                    icon: hasActiveFilter
                        ? Icons.search_off_rounded
                        : Icons.receipt_long_outlined,
                    action: hasActiveFilter
                        ? OutlinedButton.icon(
                            onPressed: () {
                              ref
                                  .read(selectedCategoryFilterProvider.notifier)
                                  .state = null;
                              ref
                                  .read(searchQueryFilterProvider.notifier)
                                  .state = '';
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Réinitialiser les filtres'),
                          )
                        : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: grouped.keys.length,
                    itemBuilder: (context, index) {
                      final dateKey = grouped.keys.elementAt(index);
                      final dayExpenses = grouped[dateKey]!;
                      final dayTotal =
                          dayExpenses.fold(0.0, (s, e) => s + e.amount);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Day Header
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  dateKey,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.7)
                                        : Colors.grey.shade700,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    Formatters.formatAmount(dayTotal,
                                        currency: currency),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Expense Items
                          ...dayExpenses.map((expense) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: ExpenseTile(
                                  expense: expense,
                                  currency: currency,
                                  onDelete: () {
                                    ref
                                        .read(expenseListProvider.notifier)
                                        .deleteExpense(expense.id);
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                            'Dépense supprimée'),
                                        action: SnackBarAction(
                                          label: 'Annuler',
                                          textColor: AppTheme.primaryLight,
                                          onPressed: () => ref
                                              .read(expenseListProvider
                                                  .notifier)
                                              .addExpense(expense),
                                        ),
                                      ),
                                    );
                                  },
                                  onTap: () => _editExpense(
                                      context, expense),
                                ),
                              )),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _editExpense(BuildContext context, Expense expense) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(existingExpense: expense),
      ),
    );
  }
}

// ─── Category Filter Chips Bar ────────────────────────────────────────────────
class _CategoryFilterBar extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelect;

  const _CategoryFilterBar({
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surface : const Color(0xFFF7F7FB),
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.grey.shade200,
          ),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          // "Tout" chip
          _FilterChip(
            label: 'Tout',
            icon: Icons.apps_rounded,
            color: AppTheme.primary,
            isSelected: selected == null,
            onTap: () => onSelect(null),
          ),
          const SizedBox(width: 8),
          ...DefaultCategories.all.map((cat) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _FilterChip(
                  label: cat.name,
                  icon: cat.icon,
                  color: cat.color,
                  isSelected: selected == cat.id,
                  onTap: () =>
                      onSelect(selected == cat.id ? null : cat.id),
                ),
              )),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade400,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isSelected ? color : Colors.grey),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? color : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
