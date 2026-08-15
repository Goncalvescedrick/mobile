import 'package:uuid/uuid.dart';
import '../models/expense.dart';

const _uuid = Uuid();

List<Expense> generateDemoExpenses() {
  final now = DateTime.now();

  Expense make({
    required String title,
    required double amount,
    required String categoryId,
    required int daysAgo,
    String note = '',
  }) {
    final date = now.subtract(Duration(days: daysAgo));
    return Expense(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      categoryId: categoryId,
      date: DateTime(date.year, date.month, date.day, 10 + daysAgo % 12, 0),
      note: note,
      createdAt: DateTime(date.year, date.month, date.day, 10 + daysAgo % 12, 1),
    );
  }

  return [
    make(title: 'Courses Marché Central', amount: 18500, categoryId: 'food', daysAgo: 0),
    make(title: 'Restaurant La Terrasse', amount: 12000, categoryId: 'food', daysAgo: 1, note: 'Déjeuner avec collègues'),
    make(title: 'Taxi moto', amount: 1500, categoryId: 'transport', daysAgo: 1),
    make(title: 'Loyer mensuel', amount: 75000, categoryId: 'housing', daysAgo: 2, note: 'Août 2026'),
    make(title: 'Pharmacie Centrale', amount: 8200, categoryId: 'health', daysAgo: 3),
    make(title: 'Carburant véhicule', amount: 25000, categoryId: 'transport', daysAgo: 4),
    make(title: 'Netflix abonnement', amount: 7500, categoryId: 'leisure', daysAgo: 5),
    make(title: 'Supermarché Score', amount: 22300, categoryId: 'food', daysAgo: 6),
    make(title: 'Vêtements CFAO', amount: 35000, categoryId: 'shopping', daysAgo: 7),
    make(title: 'Formation Flutter en ligne', amount: 15000, categoryId: 'education', daysAgo: 9, note: 'Udemy course'),
    make(title: 'Consultation médecin', amount: 10000, categoryId: 'health', daysAgo: 10),
    make(title: 'Sortie cinéma', amount: 5000, categoryId: 'leisure', daysAgo: 12, note: 'Avec la famille'),
    make(title: 'Transfert Mobile Money', amount: 20000, categoryId: 'others', daysAgo: 14),
    make(title: 'Épicerie de quartier', amount: 9500, categoryId: 'food', daysAgo: 15),
    make(title: 'Chaussures Bata', amount: 28000, categoryId: 'shopping', daysAgo: 18),
    make(title: 'Bus ligne 46', amount: 1000, categoryId: 'transport', daysAgo: 20),
    make(title: 'Livres scolaires', amount: 12500, categoryId: 'education', daysAgo: 22),
    make(title: 'Électricité CIE', amount: 18000, categoryId: 'housing', daysAgo: 25),
    make(title: 'Eau SODECI', amount: 6500, categoryId: 'housing', daysAgo: 25),
    make(title: 'Pizzeria Centro', amount: 14000, categoryId: 'food', daysAgo: 28, note: 'Soirée pizza'),
  ];
}
