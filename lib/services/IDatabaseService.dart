import '../models/expense.dart';
import '../models/category.dart';

abstract class IDatabaseService {
  Future<int> insertExpense(Expense expense);
  Future<int> updateExpense(Expense expense);
  Future<int> deleteExpense(int id);
  Future<List<Expense>> getExpenses({String? searchQuery});
  Future<List<Expense>> getExpensesByDateRange(DateTime start, DateTime end);
  Future<List<ExpenseCategory>> getCategories();
  Future<int> insertCategory(ExpenseCategory category);
  Future<int> updateCategory(ExpenseCategory category);
  Future<int> deleteCategory(int id);
  Future<String> getSetting(String key);
  Future<void> setSetting(String key, String value);
}
