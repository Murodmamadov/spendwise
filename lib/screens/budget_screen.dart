import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../models/category.dart';
import '../services/IDatabaseService.dart';
import '../services/locale_service.dart';
import '../theme/app_theme.dart';
import '../widgets/budget_progress.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  List<Expense> _expenses = [];
  List<ExpenseCategory> _categories = [];
  double _monthlyBudget = 2000;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = Provider.of<IDatabaseService>(context, listen: false);
    final expenses = await db.getExpenses();
    final categories = await db.getCategories();
    final budgetStr = await db.getSetting('monthly_budget');
    setState(() {
      _expenses = expenses;
      _categories = categories;
      _monthlyBudget = double.tryParse(budgetStr) ?? 2000;
    });
  }

  Future<void> _editBudget() async {
    final controller = TextEditingController(text: _monthlyBudget.toStringAsFixed(0));
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Месячный бюджет'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 18),
          decoration: const InputDecoration(suffixText: '₽'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value > 0) {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      final db = Provider.of<IDatabaseService>(context, listen: false);
      await db.setSetting('monthly_budget', result.toStringAsFixed(0));
      setState(() => _monthlyBudget = result);
    }
  }

  Future<void> _editCategoryBudget(ExpenseCategory cat) async {
    final controller = TextEditingController(text: cat.budget.toStringAsFixed(0));
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Бюджет: ${cat.icon} ${cat.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 18),
          decoration: const InputDecoration(suffixText: '₽'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value >= 0) {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      final db = Provider.of<IDatabaseService>(context, listen: false);
      await db.updateCategory(cat.copyWith(budget: result));
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleService>(context);
    final total = _expenses.fold(0.0, (s, e) => s + e.amount);
    final progressPct = (total / _monthlyBudget).clamp(0.0, 1.0);
    final progressColor = progressPct > 0.8
        ? AppColors.danger
        : progressPct > 0.6
            ? AppColors.warning
            : AppColors.primary;

    final activeCategories = _categories.where((c) => c.budget > 0).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          locale.translate('budget'),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Text(
          'Июнь 2026',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _editBudget,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      locale.translate('monthly_budget'),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '$_monthlyBudget ₽',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progressPct,
                    backgroundColor: AppColors.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${locale.translate('spent_label')} ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      '${locale.translate('remaining_label')} ${(_monthlyBudget - total).toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          locale.translate('by_categories'),
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 10),
        ...activeCategories.map((cat) {
          final spent = _expenses
              .where((e) => e.categoryId == cat.id)
              .fold(0.0, (s, e) => s + e.amount);

          return GestureDetector(
            onTap: () => _editCategoryBudget(cat),
            child: BudgetProgress(
              label: '${cat.icon} ${cat.name}',
              spent: spent,
              budget: cat.budget,
              color: AppTheme.parseColor(cat.color),
              showWarning: true,
            ),
          );
        }),
        const SizedBox(height: 6),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.surfaceVariant),
          ),
          child: Text(locale.translate('optimize_budget')),
        ),
      ],
    );
  }
}
