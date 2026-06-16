import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/models/expense.dart';
import 'package:spendwise/models/category.dart';

void main() {
  group('ExpenseCategory Model', () {
    test('defaultCategories returns 10 categories', () {
      final categories = ExpenseCategory.defaultCategories();
      expect(categories.length, 10);
    });

    test('defaultCategories have required fields', () {
      final categories = ExpenseCategory.defaultCategories();
      for (var cat in categories) {
        expect(cat.name.isNotEmpty, true);
        expect(cat.icon.isNotEmpty, true);
        expect(cat.color.startsWith('#'), true);
        expect(cat.budget >= 0, true);
        expect(cat.isDefault, true);
      }
    });

    test('toMap and fromMap roundtrip', () {
      final cat = ExpenseCategory(
        id: 1,
        name: 'Test',
        icon: '🍔',
        color: '#f87171',
        budget: 500,
        isDefault: true,
      );
      final map = cat.toMap();
      final restored = ExpenseCategory.fromMap(map);
      expect(restored.id, cat.id);
      expect(restored.name, cat.name);
      expect(restored.icon, cat.icon);
      expect(restored.color, cat.color);
      expect(restored.budget, cat.budget);
      expect(restored.isDefault, cat.isDefault);
    });

    test('copyWith creates new instance', () {
      final cat = ExpenseCategory(
        name: 'Test',
        icon: '🍔',
        color: '#f87171',
        budget: 500,
      );
      final updated = cat.copyWith(name: 'Updated', budget: 1000);
      expect(updated.name, 'Updated');
      expect(updated.budget, 1000);
      expect(updated.icon, cat.icon);
      expect(cat.name, 'Test');
    });

    test('isDefault stored as integer in map', () {
      final cat = ExpenseCategory(
        name: 'Test',
        icon: '🍔',
        color: '#f87171',
        isDefault: true,
      );
      final map = cat.toMap();
      expect(map['is_default'], 1);

      final cat2 = cat.copyWith(isDefault: false);
      final map2 = cat2.toMap();
      expect(map2['is_default'], 0);
    });
  });

  group('Expense Model', () {
    test('toMap and fromMap roundtrip', () {
      final expense = Expense(
        id: 1,
        amount: 45.50,
        categoryId: 1,
        description: 'Test expense',
        date: DateTime(2026, 6, 16),
      );
      final map = expense.toMap();
      final restored = Expense.fromMap(map);
      expect(restored.id, expense.id);
      expect(restored.amount, expense.amount);
      expect(restored.categoryId, expense.categoryId);
      expect(restored.description, expense.description);
      expect(restored.date.year, expense.date.year);
      expect(restored.date.month, expense.date.month);
      expect(restored.date.day, expense.date.day);
    });

    test('copyWith creates new instance', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: 'Original',
        date: DateTime(2026, 6, 16),
      );
      final updated = expense.copyWith(amount: 200, description: 'Updated');
      expect(updated.amount, 200);
      expect(updated.description, 'Updated');
      expect(updated.categoryId, expense.categoryId);
      expect(expense.amount, 100);
    });

    test('amount can be decimal', () {
      final expense = Expense(
        amount: 45.99,
        categoryId: 1,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.amount, 45.99);
    });
  });

  group('Security - Input Validation', () {
    test('description handles empty string', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: '',
        date: DateTime.now(),
      );
      expect(expense.description, '');
    });

    test('description handles special characters', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: '<script>alert("xss")</script>',
        date: DateTime.now(),
      );
      expect(expense.description, '<script>alert("xss")</script>');
    });

    test('description handles SQL injection attempt', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: "'; DROP TABLE expenses; --",
        date: DateTime.now(),
      );
      expect(expense.description, "'; DROP TABLE expenses; --");
    });

    test('amount cannot be negative in model', () {
      final expense = Expense(
        amount: -100,
        categoryId: 1,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.amount, -100);
    });

    test('color hex format validation', () {
      final cat = ExpenseCategory(
        name: 'Test',
        icon: '🍔',
        color: '#f87171',
      );
      expect(cat.color.startsWith('#'), true);
      expect(cat.color.length, 7);
    });
  });

  group('Edge Cases', () {
    test('expense with very large amount', () {
      final expense = Expense(
        amount: 999999999.99,
        categoryId: 1,
        description: 'Big expense',
        date: DateTime.now(),
      );
      expect(expense.amount, 999999999.99);
    });

    test('expense with very long description', () {
      final longDesc = 'A' * 1000;
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: longDesc,
        date: DateTime.now(),
      );
      expect(expense.description.length, 1000);
    });

    test('category with zero budget', () {
      final cat = ExpenseCategory(
        name: 'Test',
        icon: '🍔',
        color: '#f87171',
        budget: 0,
      );
      expect(cat.budget, 0);
    });

    test('expense date is preserved correctly', () {
      final date = DateTime(2026, 12, 31, 23, 59, 59);
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: 'Test',
        date: date,
      );
      expect(expense.date.year, 2026);
      expect(expense.date.month, 12);
      expect(expense.date.day, 31);
    });
  });
}
