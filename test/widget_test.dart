import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:expense_tracker/core/formatters.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/widgets/common_widgets.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR', null);
    Intl.defaultLocale = 'fr_FR';
  });

  group('Formatters Unit Tests', () {
    test('formatAmount formats number and currency with French space grouping', () {
      final formatted = Formatters.formatAmount(50000, currency: 'FCFA');
      expect(formatted.contains('50'), isTrue);
      expect(formatted.contains('000'), isTrue);
      expect(formatted.endsWith('FCFA'), isTrue);
    });

    test('formatAmountShort formats thousands and millions', () {
      expect(Formatters.formatAmountShort(500), '500');
      expect(Formatters.formatAmountShort(1500), '2k');
      expect(Formatters.formatAmountShort(2500000), '2.5M');
    });

    test('formatRelativeDate returns Aujourd\'hui for today', () {
      final now = DateTime.now();
      expect(Formatters.formatRelativeDate(now), "Aujourd'hui");
    });

    test('formatRelativeDate returns Hier for yesterday', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(Formatters.formatRelativeDate(yesterday), 'Hier');
    });

    test('formatRelativeDate returns À venir for future date', () {
      final tomorrow = DateTime.now().add(const Duration(days: 2));
      expect(Formatters.formatRelativeDate(tomorrow), 'À venir');
    });

    test('formatMonthShort returns capitalized 3-letter month', () {
      final date = DateTime(2026, 8, 15);
      final monthShort = Formatters.formatMonthShort(date);
      expect(monthShort.length, inInclusiveRange(3, 4));
    });
  });

  group('Model Unit Tests', () {
    test('DefaultCategories.getById returns category or fallback', () {
      final food = DefaultCategories.getById('food');
      expect(food.name, 'Alimentation');

      final fallback = DefaultCategories.getById('non_existent_id');
      expect(fallback.id, 'others');
    });

    test('Expense copyWith retains unchanged values and updates specified', () {
      final now = DateTime.now();
      final original = Expense(
        id: '123',
        title: 'Café',
        amount: 500,
        categoryId: 'food',
        date: now,
        note: 'Matinal',
        createdAt: now,
      );

      final updated = original.copyWith(amount: 600, title: 'Café Croissant');
      expect(updated.id, '123');
      expect(updated.title, 'Café Croissant');
      expect(updated.amount, 600);
      expect(updated.note, 'Matinal');
    });
  });

  group('Widget Component Tests', () {
    testWidgets('AmountCard displays label, formatted amount and currency', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AmountCard(
              label: 'Total dépenses',
              amount: 25000,
              currency: 'FCFA',
            ),
          ),
        ),
      );

      expect(find.text('Total dépenses'), findsOneWidget);
      expect(find.textContaining('25'), findsOneWidget);
      expect(find.textContaining('FCFA'), findsOneWidget);
    });

    testWidgets('EmptyStateWidget renders title and subtitle correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget(
              title: 'Aucune donnée',
              subtitle: 'Ajoutez une dépense pour commencer',
            ),
          ),
        ),
      );

      expect(find.text('Aucune donnée'), findsOneWidget);
      expect(find.text('Ajoutez une dépense pour commencer'), findsOneWidget);
    });

    testWidgets('CategoryButton renders category name and responds to tap', (tester) async {
      bool tapped = false;
      final cat = DefaultCategories.getById('transport');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryButton(
              category: cat,
              isSelected: false,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Transport'), findsOneWidget);
      await tester.tap(find.byType(CategoryButton));
      expect(tapped, isTrue);
    });
  });
}
