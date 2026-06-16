import '../models/expense.dart';
import '../models/category.dart';
import 'IDatabaseService.dart';

class DatabaseServiceWeb implements IDatabaseService {
  final List<Expense> _expenses = [];
  List<ExpenseCategory> _categories = [];
  final Map<String, String> _settings = {'monthly_budget': '2000', 'language': 'ru'};
  int _nextExpenseId = 1;
  int _nextCategoryId = 1;

  DatabaseServiceWeb() {
    _categories = ExpenseCategory.defaultCategories().asMap().entries.map((e) {
      return e.value.copyWith(id: e.key + 1);
    }).toList();
    _nextCategoryId = _categories.length + 1;
  }

  @override
  Future<int> insertExpense(Expense expense) async {
    final newExpense = expense.copyWith(id: _nextExpenseId++);
    _expenses.insert(0, newExpense);
    return newExpense.id!;
  }

  @override
  Future<int> updateExpense(Expense expense) async {
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) _expenses[index] = expense;
    return 1;
  }

  @override
  Future<int> deleteExpense(int id) async {
    _expenses.removeWhere((e) => e.id == id);
    return 1;
  }

  @override
  Future<List<Expense>> getExpenses({String? searchQuery}) async {
    if (searchQuery != null && searchQuery.isNotEmpty) {
      return _expenses
          .where((e) =>
              e.description.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }
    return List.from(_expenses);
  }

  @override
  Future<List<Expense>> getExpensesByDateRange(
      DateTime start, DateTime end) async {
    return _expenses
        .where((e) =>
            e.date.isAfter(start.subtract(const Duration(days: 1))) &&
            e.date.isBefore(end.add(const Duration(days: 1))))
        .toList();
  }

  @override
  Future<List<ExpenseCategory>> getCategories() async {
    return List.from(_categories);
  }

  @override
  Future<int> insertCategory(ExpenseCategory category) async {
    final newCat = category.copyWith(id: _nextCategoryId++);
    _categories.add(newCat);
    return newCat.id!;
  }

  @override
  Future<int> updateCategory(ExpenseCategory category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) _categories[index] = category;
    return 1;
  }

  @override
  Future<int> deleteCategory(int id) async {
    _categories.removeWhere((c) => c.id == id && !c.isDefault);
    return 1;
  }

  @override
  Future<String> getSetting(String key) async {
    return _settings[key] ?? '';
  }

  @override
  Future<void> setSetting(String key, String value) async {
    _settings[key] = value;
  }
}
