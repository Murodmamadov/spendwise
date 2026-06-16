import 'package:flutter/material.dart';
import 'IDatabaseService.dart';

class LocaleService extends ChangeNotifier {
  final IDatabaseService _db;
  Locale _locale = const Locale('ru');

  LocaleService(this._db);

  Locale get locale => _locale;

  Future<void> loadLocale() async {
    final lang = await _db.getSetting('language');
    _locale = Locale(lang.isNotEmpty ? lang : 'ru');
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    await _db.setSetting('language', locale.languageCode);
    notifyListeners();
  }

  String translate(String key) {
    return _translations[locale.languageCode]?[key] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'ru': {
      'app_name': 'SpendWise',
      'home': 'Главная',
      'add': 'Добавить',
      'history': 'История',
      'analytics': 'Аналитика',
      'budget': 'Бюджет',
      'spent': 'ПОТРАЧЕНО',
      'remaining': 'осталось',
      'today': 'Сегодня',
      'yesterday': 'Вчера',
      'recent_expenses': 'ПОСЛЕДНИЕ РАСХОДЫ',
      'new_expense': 'Новый расход',
      'amount': 'СУММА',
      'category': 'КАТЕГОРИЯ',
      'description': 'ОПИСАНИЕ',
      'description_hint': 'Кафе, продукты, такси...',
      'date': 'ДАТА',
      'save_expense': 'Сохранить расход',
      'search_expenses': 'Поиск расходов...',
      'no_results': 'Ничего не найдено',
      'delete': 'Удалить',
      'total': 'всего',
      'by_categories': 'ПО КАТЕГОРИЯМ',
      'trend_7_days': 'ТРЕНД ЗА 7 ДНЕЙ',
      'avg_per_day': 'Средний расход/день',
      'monthly_budget': 'Общий бюджет',
      'spent_label': 'Потрачено:',
      'remaining_label': 'Остаток:',
      'optimize_budget': 'Оптимизировать бюджет с ИИ',
      'add_category': 'Добавить категорию',
      'edit_category': 'Редактировать',
      'cancel': 'Отмена',
      'save': 'Сохранить',
      'name': 'Название',
      'icon': 'Иконка',
      'color': 'Цвет',
      'budget_amount': 'Бюджет',
      'delete_category': 'Удалить категорию',
      'settings': 'Настройки',
      'language': 'Язык',
      'russian': 'Русский',
      'english': 'English',
      'records': 'ЗАПИСЕЙ',
    },
    'en': {
      'app_name': 'SpendWise',
      'home': 'Home',
      'add': 'Add',
      'history': 'History',
      'analytics': 'Analytics',
      'budget': 'Budget',
      'spent': 'SPENT',
      'remaining': 'remaining',
      'today': 'Today',
      'yesterday': 'Yesterday',
      'recent_expenses': 'RECENT EXPENSES',
      'new_expense': 'New Expense',
      'amount': 'AMOUNT',
      'category': 'CATEGORY',
      'description': 'DESCRIPTION',
      'description_hint': 'Cafe, groceries, taxi...',
      'date': 'DATE',
      'save_expense': 'Save Expense',
      'search_expenses': 'Search expenses...',
      'no_results': 'Nothing found',
      'delete': 'Delete',
      'total': 'total',
      'by_categories': 'BY CATEGORIES',
      'trend_7_days': '7-DAY TREND',
      'avg_per_day': 'Average expense/day',
      'monthly_budget': 'Monthly Budget',
      'spent_label': 'Spent:',
      'remaining_label': 'Remaining:',
      'optimize_budget': 'Optimize budget with AI',
      'add_category': 'Add Category',
      'edit_category': 'Edit',
      'cancel': 'Cancel',
      'save': 'Save',
      'name': 'Name',
      'icon': 'Icon',
      'color': 'Color',
      'budget_amount': 'Budget',
      'delete_category': 'Delete Category',
      'settings': 'Settings',
      'language': 'Language',
      'russian': 'Русский',
      'english': 'English',
      'records': 'RECORDS',
    },
  };
}
