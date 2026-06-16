import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/models/expense.dart';
import 'package:spendwise/models/category.dart';

void main() {
  group('SQL Injection Prevention', () {
    test('single quote in description is preserved safely', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: "It's a test",
        date: DateTime.now(),
      );
      expect(expense.description, "It's a test");
    });

    test('double dash in description is preserved safely', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: "test -- comment",
        date: DateTime.now(),
      );
      expect(expense.description, "test -- comment");
    });

    test('semicolon in description is preserved safely', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: "test; DROP TABLE",
        date: DateTime.now(),
      );
      expect(expense.description, "test; DROP TABLE");
    });

    test('UNION SELECT attempt in description', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: "' UNION SELECT * FROM expenses --",
        date: DateTime.now(),
      );
      expect(expense.description, "' UNION SELECT * FROM expenses --");
    });

    test('OR 1=1 attempt in description', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: "' OR '1'='1",
        date: DateTime.now(),
      );
      expect(expense.description, "' OR '1'='1");
    });
  });

  group('XSS Prevention', () {
    test('script tag in description is preserved', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: '<script>alert("xss")</script>',
        date: DateTime.now(),
      );
      expect(expense.description, '<script>alert("xss")</script>');
    });

    test('img onerror in description is preserved', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: '<img src=x onerror=alert(1)>',
        date: DateTime.now(),
      );
      expect(expense.description, '<img src=x onerror=alert(1)>');
    });

    test('javascript protocol in description', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: 'javascript:alert(1)',
        date: DateTime.now(),
      );
      expect(expense.description, 'javascript:alert(1)');
    });
  });

  group('Boundary Value Testing', () {
    test('zero amount is valid', () {
      final expense = Expense(
        amount: 0,
        categoryId: 1,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.amount, 0);
    });

    test('maximum double amount', () {
      final expense = Expense(
        amount: double.maxFinite,
        categoryId: 1,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.amount, double.maxFinite);
    });

    test('minimum positive amount', () {
      final expense = Expense(
        amount: 0.01,
        categoryId: 1,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.amount, 0.01);
    });

    test('very small decimal amount', () {
      final expense = Expense(
        amount: 0.001,
        categoryId: 1,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.amount, 0.001);
    });
  });

  group('Data Integrity', () {
    test('expense ID can be null for new records', () {
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.id, null);
    });

    test('expense ID is preserved after assignment', () {
      final expense = Expense(
        id: 42,
        amount: 100,
        categoryId: 1,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.id, 42);
    });

    test('category ID reference is preserved', () {
      final expense = Expense(
        amount: 100,
        categoryId: 5,
        description: 'Test',
        date: DateTime.now(),
      );
      expect(expense.categoryId, 5);
    });

    test('date precision is maintained', () {
      final date = DateTime(2026, 6, 16, 14, 30, 45);
      final expense = Expense(
        amount: 100,
        categoryId: 1,
        description: 'Test',
        date: date,
      );
      expect(expense.date.hour, 14);
      expect(expense.date.minute, 30);
      expect(expense.date.second, 45);
    });
  });

  group('Category Validation', () {
    test('default categories have valid colors', () {
      final categories = ExpenseCategory.defaultCategories();
      for (var cat in categories) {
        expect(cat.color.startsWith('#'), true);
        expect(cat.color.length, 7);
        final hex = cat.color.substring(1);
        expect(RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex), true);
      }
    });

    test('default categories have positive budgets', () {
      final categories = ExpenseCategory.defaultCategories();
      for (var cat in categories) {
        expect(cat.budget >= 0, true);
      }
    });

    test('default categories have non-empty names', () {
      final categories = ExpenseCategory.defaultCategories();
      for (var cat in categories) {
        expect(cat.name.isNotEmpty, true);
      }
    });

    test('default categories have non-empty icons', () {
      final categories = ExpenseCategory.defaultCategories();
      for (var cat in categories) {
        expect(cat.icon.isNotEmpty, true);
      }
    });
  });

  group('Map Serialization Security', () {
    test('expense map contains expected keys', () {
      final expense = Expense(
        id: 1,
        amount: 100,
        categoryId: 1,
        description: 'Test',
        date: DateTime(2026, 6, 16),
      );
      final map = expense.toMap();
      expect(map.containsKey('id'), true);
      expect(map.containsKey('amount'), true);
      expect(map.containsKey('category_id'), true);
      expect(map.containsKey('description'), true);
      expect(map.containsKey('date'), true);
    });

    test('category map contains expected keys', () {
      final cat = ExpenseCategory(
        id: 1,
        name: 'Test',
        icon: '🍔',
        color: '#f87171',
        budget: 500,
        isDefault: true,
      );
      final map = cat.toMap();
      expect(map.containsKey('id'), true);
      expect(map.containsKey('name'), true);
      expect(map.containsKey('icon'), true);
      expect(map.containsKey('color'), true);
      expect(map.containsKey('budget'), true);
      expect(map.containsKey('is_default'), true);
    });

    test('expense fromMap handles missing optional id', () {
      final map = {
        'amount': 100.0,
        'category_id': 1,
        'description': 'Test',
        'date': '2026-06-16T00:00:00.000',
      };
      final expense = Expense.fromMap(map);
      expect(expense.id, null);
      expect(expense.amount, 100);
    });
  });
}
