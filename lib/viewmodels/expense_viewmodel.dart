import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../services/hive_service.dart';

// ─── Expense List Provider ───────────────────────────────────────────────────
final expenseListProvider =
    StateNotifierProvider<ExpenseNotifier, List<Expense>>((ref) {
  return ExpenseNotifier();
});

class ExpenseNotifier extends StateNotifier<List<Expense>> {
  ExpenseNotifier() : super([]) {
    _load();
    _listenToBox();
  }

  void _load() {
    state = HiveService.getAllExpenses();
  }

  void _listenToBox() {
    HiveService.expenseBox.listenable().addListener(_load);
  }

  Future<void> addExpense(Expense expense) async {
    await HiveService.addExpense(expense);
    _load();
  }

  Future<void> deleteExpense(String id) async {
    await HiveService.deleteExpense(id);
    _load();
  }

  Future<void> updateExpense(Expense expense) async {
    await HiveService.updateExpense(expense);
    _load();
  }

  Future<void> clearAll() async {
    await HiveService.clearAllData();
    _load();
  }
}

// ─── Current Month Expenses ───────────────────────────────────────────────────
final currentMonthExpensesProvider = Provider<List<Expense>>((ref) {
  final all = ref.watch(expenseListProvider);
  final now = DateTime.now();
  return all
      .where((e) => e.date.year == now.year && e.date.month == now.month)
      .toList();
});

// ─── Current Month Total ──────────────────────────────────────────────────────
final currentMonthTotalProvider = Provider<double>((ref) {
  final expenses = ref.watch(currentMonthExpensesProvider);
  return expenses.fold(0.0, (sum, e) => sum + e.amount);
});

// ─── Monthly Budget ───────────────────────────────────────────────────────────
final monthlyBudgetProvider =
    StateNotifierProvider<BudgetNotifier, double>((ref) {
  return BudgetNotifier();
});

class BudgetNotifier extends StateNotifier<double> {
  BudgetNotifier() : super(HiveService.getMonthlyBudget());

  Future<void> setBudget(double budget) async {
    await HiveService.setMonthlyBudget(budget);
    state = budget;
  }
}

// ─── Currency ─────────────────────────────────────────────────────────────────
final currencyProvider =
    StateNotifierProvider<CurrencyNotifier, String>((ref) {
  return CurrencyNotifier();
});

class CurrencyNotifier extends StateNotifier<String> {
  CurrencyNotifier() : super(HiveService.getCurrency());

  Future<void> setCurrency(String currency) async {
    await HiveService.setCurrency(currency);
    state = currency;
  }
}

// ─── Theme Mode ───────────────────────────────────────────────────────────────
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(_modeFromString(HiveService.getThemeMode()));

  static ThemeMode _modeFromString(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _modeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await HiveService.setThemeMode(_modeToString(mode));
    state = mode;
  }
}

// ─── Active Navigation Tab ───────────────────────────────────────────────────
final currentTabIndexProvider = StateProvider<int>((ref) => 0);

// ─── Search & Category Filter for History ────────────────────────────────────
final selectedCategoryFilterProvider = StateProvider<String?>((ref) => null);
final searchQueryFilterProvider = StateProvider<String>((ref) => '');

final filteredExpensesProvider = Provider<List<Expense>>((ref) {
  final all = ref.watch(expenseListProvider);
  final filter = ref.watch(selectedCategoryFilterProvider);
  final query = ref.watch(searchQueryFilterProvider).trim().toLowerCase();

  return all.where((e) {
    final matchesCategory = filter == null || e.categoryId == filter;
    final matchesQuery = query.isEmpty ||
        e.title.toLowerCase().contains(query) ||
        e.note.toLowerCase().contains(query);
    return matchesCategory && matchesQuery;
  }).toList();
});

// ─── Stats Period ─────────────────────────────────────────────────────────────
enum StatsPeriod { thisMonth, threeMonths, sixMonths, thisYear }

final statsPeriodProvider =
    StateProvider<StatsPeriod>((ref) => StatsPeriod.thisMonth);

final statsExpensesProvider = Provider<List<Expense>>((ref) {
  final all = ref.watch(expenseListProvider);
  final period = ref.watch(statsPeriodProvider);
  final now = DateTime.now();

  DateTime from;
  switch (period) {
    case StatsPeriod.thisMonth:
      from = DateTime(now.year, now.month, 1);
      break;
    case StatsPeriod.threeMonths:
      from = DateTime(now.year, now.month - 2, 1);
      break;
    case StatsPeriod.sixMonths:
      from = DateTime(now.year, now.month - 5, 1);
      break;
    case StatsPeriod.thisYear:
      from = DateTime(now.year, 1, 1);
      break;
  }

  return all.where((e) => e.date.isAfter(from) || e.date.isAtSameMomentAs(from)).toList();
});

// ─── Category Totals (for charts) ────────────────────────────────────────────
final categoryTotalsProvider = Provider<Map<String, double>>((ref) {
  final expenses = ref.watch(statsExpensesProvider);
  final Map<String, double> totals = {};
  for (final e in expenses) {
    totals[e.categoryId] = (totals[e.categoryId] ?? 0.0) + e.amount;
  }
  return totals;
});

final dashboardCategoryTotalsProvider = Provider<Map<String, double>>((ref) {
  final expenses = ref.watch(currentMonthExpensesProvider);
  final Map<String, double> totals = {};
  for (final e in expenses) {
    totals[e.categoryId] = (totals[e.categoryId] ?? 0.0) + e.amount;
  }
  return totals;
});

// ─── Monthly Bar Chart Data (Continuous Timeline) ───────────────────────────
final monthlyTotalsProvider = Provider<Map<DateTime, double>>((ref) {
  final expenses = ref.watch(statsExpensesProvider);
  final period = ref.watch(statsPeriodProvider);
  final now = DateTime.now();

  int count;
  switch (period) {
    case StatsPeriod.thisMonth:
      count = 1;
      break;
    case StatsPeriod.threeMonths:
      count = 3;
      break;
    case StatsPeriod.sixMonths:
      count = 6;
      break;
    case StatsPeriod.thisYear:
      count = now.month;
      break;
  }

  // Pre-fill chronological months with 0.0
  final Map<DateTime, double> totals = {};
  for (int i = count - 1; i >= 0; i--) {
    final mDate = DateTime(now.year, now.month - i, 1);
    totals[DateTime(mDate.year, mDate.month)] = 0.0;
  }

  // Accumulate amounts
  for (final e in expenses) {
    final key = DateTime(e.date.year, e.date.month);
    if (totals.containsKey(key)) {
      totals[key] = (totals[key] ?? 0.0) + e.amount;
    }
  }

  return totals;
});
