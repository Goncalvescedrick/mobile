import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

class DefaultCategories {
  static const List<Category> all = [
    Category(
      id: 'food',
      name: 'Alimentation',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFFF6B6B),
    ),
    Category(
      id: 'transport',
      name: 'Transport',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF4ECDC4),
    ),
    Category(
      id: 'housing',
      name: 'Logement',
      icon: Icons.home_rounded,
      color: Color(0xFF45B7D1),
    ),
    Category(
      id: 'health',
      name: 'Santé',
      icon: Icons.favorite_rounded,
      color: Color(0xFF96CEB4),
    ),
    Category(
      id: 'leisure',
      name: 'Loisirs',
      icon: Icons.sports_esports_rounded,
      color: Color(0xFFFFEAA7),
    ),
    Category(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFDDA0DD),
    ),
    Category(
      id: 'education',
      name: 'Éducation',
      icon: Icons.school_rounded,
      color: Color(0xFF98D8C8),
    ),
    Category(
      id: 'others',
      name: 'Autres',
      icon: Icons.category_rounded,
      color: Color(0xFFB0BEC5),
    ),
  ];

  static Category getById(String id) {
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => all.last,
    );
  }
}
