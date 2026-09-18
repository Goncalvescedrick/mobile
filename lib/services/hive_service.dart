import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';

const String _boxName = 'expenses';
const String _settingsBoxName = 'settings';

class HiveService {
  static Box<Expense>? _expenseBox;
  static Box? _settingsBox;
  static const _uuid = Uuid();

  static Future<void> init() async {
    _expenseBox = await Hive.openBox<Expense>(_boxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
  }

  static Box<Expense> get expenseBox {
    if (_expenseBox == null || !_expenseBox!.isOpen) {
      throw Exception('Hive expense box not initialized');
    }
    return _expenseBox!;
  }

  static Box get settingsBox {
    if (_settingsBox == null || !_settingsBox!.isOpen) {
      throw Exception('Hive settings box not initialized');
    }
    return _settingsBox!;
  }

  // Expense CRUD
  static Future<void> addExpense(Expense expense) async {
    await expenseBox.put(expense.id, expense);
  }

  static Future<void> deleteExpense(String id) async {
    await expenseBox.delete(id);
  }

  static Future<void> updateExpense(Expense expense) async {
    await expenseBox.put(expense.id, expense);
  }

  static List<Expense> getAllExpenses() {
    return expenseBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Settings
  static double getMonthlyBudget() {
    final val = _settingsBox?.get('monthly_budget', defaultValue: 0.0);
    if (val is num) return val.toDouble();
    return 0.0;
  }

  static Future<void> setMonthlyBudget(double budget) async {
    await _settingsBox?.put('monthly_budget', budget);
  }

  static String getThemeMode() {
    return _settingsBox?.get('theme_mode', defaultValue: 'system') ?? 'system';
  }

  static Future<void> setThemeMode(String mode) async {
    await _settingsBox?.put('theme_mode', mode);
  }

  static String getCurrency() {
    return _settingsBox?.get('currency', defaultValue: 'FCFA') ?? 'FCFA';
  }

  static Future<void> setCurrency(String currency) async {
    await _settingsBox?.put('currency', currency);
  }

  static bool isFirstLaunch() {
    return _settingsBox?.get('first_launch', defaultValue: true) ?? true;
  }

  static Future<void> setFirstLaunch(bool value) async {
    await _settingsBox?.put('first_launch', value);
  }

  static Future<void> clearAllData() async {
    await expenseBox.clear();
  }

  static String generateId() => _uuid.v4();
}
