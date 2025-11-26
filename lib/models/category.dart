import 'package:flutter/material.dart';

class Category {
  final int? id;
  final String name;
  final IconData icon;
  final Color color;
  final String type; // 'income' or 'expense'

  Category({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconCode': icon.codePoint,
      'colorValue': color.value,
      'type': type,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      icon: IconData(map['iconCode'] as int, fontFamily: 'MaterialIcons'),
      color: Color(map['colorValue'] as int),
      type: map['type'] as String,
    );
  }
}

// Default categories
class DefaultCategories {
  static List<Category> get expenseCategories => [
        Category(
          name: 'Food',
          icon: Icons.restaurant,
          color: const Color(0xFFFF6B6B),
          type: 'expense',
        ),
        Category(
          name: 'Transport',
          icon: Icons.directions_car,
          color: const Color(0xFF4ECDC4),
          type: 'expense',
        ),
        Category(
          name: 'Shopping',
          icon: Icons.shopping_bag,
          color: const Color(0xFFFFBE0B),
          type: 'expense',
        ),
        Category(
          name: 'Entertainment',
          icon: Icons.movie,
          color: const Color(0xFFFA8BFF),
          type: 'expense',
        ),
        Category(
          name: 'Bills',
          icon: Icons.receipt_long,
          color: const Color(0xFFFF5252),
          type: 'expense',
        ),
        Category(
          name: 'Health',
          icon: Icons.local_hospital,
          color: const Color(0xFF69F0AE),
          type: 'expense',
        ),
        Category(
          name: 'Education',
          icon: Icons.school,
          color: const Color(0xFF448AFF),
          type: 'expense',
        ),
        Category(
          name: 'Other',
          icon: Icons.more_horiz,
          color: const Color(0xFF9E9E9E),
          type: 'expense',
        ),
      ];

  static List<Category> get incomeCategories => [
        Category(
          name: 'Salary',
          icon: Icons.attach_money,
          color: const Color(0xFF4CAF50),
          type: 'income',
        ),
        Category(
          name: 'Freelance',
          icon: Icons.work,
          color: const Color(0xFF66BB6A),
          type: 'income',
        ),
        Category(
          name: 'Investment',
          icon: Icons.trending_up,
          color: const Color(0xFF81C784),
          type: 'income',
        ),
        Category(
          name: 'Gift',
          icon: Icons.card_giftcard,
          color: const Color(0xFFA5D6A7),
          type: 'income',
        ),
        Category(
          name: 'Other',
          icon: Icons.more_horiz,
          color: const Color(0xFF9E9E9E),
          type: 'income',
        ),
      ];

  static List<Category> get allCategories => [
        ...expenseCategories,
        ...incomeCategories,
      ];
}
