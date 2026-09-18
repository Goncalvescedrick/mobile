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
    make(title: 'Loyer mensuel', amount: 75000, categoryId: 'housing', daysAgo: 2, note: 'Loyer en cours'),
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
    // Mois précédent (-1 mois)
    make(title: 'Loyer mensuel', amount: 75000, categoryId: 'housing', daysAgo: 33),
    make(title: 'Courses Carrefour', amount: 32000, categoryId: 'food', daysAgo: 36),
    make(title: 'Vidange & Révision Auto', amount: 45000, categoryId: 'transport', daysAgo: 40),
    make(title: 'Abonnement Salle de sport', amount: 20000, categoryId: 'health', daysAgo: 44),
    make(title: 'Dîner Gastronomique', amount: 28000, categoryId: 'food', daysAgo: 48),
    // Mois précédent (-2 mois)
    make(title: 'Loyer mensuel', amount: 75000, categoryId: 'housing', daysAgo: 63),
    make(title: 'Billets concert', amount: 15000, categoryId: 'leisure', daysAgo: 68),
    make(title: 'Courses Hypermarché', amount: 29000, categoryId: 'food', daysAgo: 72),
    make(title: 'Lunettes de vue', amount: 55000, categoryId: 'health', daysAgo: 76),
    make(title: 'Carburant Total', amount: 24000, categoryId: 'transport', daysAgo: 82),
    // Mois précédent (-3 mois)
    make(title: 'Loyer mensuel', amount: 75000, categoryId: 'housing', daysAgo: 94),
    make(title: 'Achats Maison Déco', amount: 42000, categoryId: 'shopping', daysAgo: 100),
    make(title: 'Courses marché', amount: 19000, categoryId: 'food', daysAgo: 105),
  ];
}
