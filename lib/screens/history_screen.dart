import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../models/category.dart';
import '../services/IDatabaseService.dart';
import '../services/locale_service.dart';
import '../theme/app_theme.dart';
import '../widgets/expense_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Expense> _expenses = [];
  List<ExpenseCategory> _categories = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = Provider.of<IDatabaseService>(context, listen: false);
    final expenses = await db.getExpenses(searchQuery: _searchQuery);
    final categories = await db.getCategories();
    setState(() {
      _expenses = expenses;
      _categories = categories;
    });
  }

  ExpenseCategory _getCategory(int id) {
    return _categories.firstWhere(
      (c) => c.id == id,
      orElse: () => _categories.last,
    );
  }

  String _formatAmount(double amount) {
    return '${amount.toStringAsFixed(2)} ₽';
  }

  String _dayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final expenseDate = DateTime(date.year, date.month, date.day);

    if (expenseDate == today) return 'Сегодня';
    if (expenseDate == yesterday) return 'Вчера';
    return '${date.day}.${date.month}';
  }

  Future<void> _deleteExpense(int id) async {
    final db = Provider.of<IDatabaseService>(context, listen: false);
    await db.deleteExpense(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleService>(context);
    final total = _expenses.fold(0.0, (s, e) => s + e.amount);

    final Map<String, List<Expense>> groups = {};
    for (var e in _expenses) {
      final key = '${e.date.year}-${e.date.month}-${e.date.day}';
      groups.putIfAbsent(key, () => []).add(e);
    }
    final sortedDates = groups.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                locale.translate('history'),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _formatAmount(total),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: AppColors.textMuted,
                  size: 16,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                      _loadData();
                    },
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      hintText: locale.translate('search_expenses'),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _expenses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search_off,
                        color: AppColors.textMuted,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        locale.translate('no_results'),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, index) {
                    final dateKey = sortedDates[index];
                    final parts = dateKey.split('-');
                    final date = DateTime(
                      int.parse(parts[0]),
                      int.parse(parts[1]),
                      int.parse(parts[2]),
                    );
                    final dayExpenses = groups[dateKey]!;
                    final dayTotal = dayExpenses.fold(0.0, (s, e) => s + e.amount);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _dayLabel(date),
                              style: const TextStyle(
                                color: AppColors.textDim,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              _formatAmount(dayTotal),
                              style: const TextStyle(
                                color: AppColors.textDim,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ...dayExpenses.map((e) => ExpenseCard(
                          expense: e,
                          category: _getCategory(e.categoryId),
                          onDelete: () => _deleteExpense(e.id!),
                        )),
                        const SizedBox(height: 14),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}
