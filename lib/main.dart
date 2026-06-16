import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/IDatabaseService.dart';
import 'services/database_factory.dart';
import 'services/locale_service.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/history_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/budget_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final IDatabaseService db = createDatabaseService();
  final localeService = LocaleService(db);
  await localeService.loadLocale();

  runApp(
    MultiProvider(
      providers: [
        Provider<IDatabaseService>.value(value: db),
        ChangeNotifierProvider<LocaleService>.value(value: localeService),
      ],
      child: const SpendWiseApp(),
    ),
  );
}

class SpendWiseApp extends StatelessWidget {
  const SpendWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleService>(context);

    return MaterialApp(
      title: 'SpendWise',
      theme: AppTheme.darkTheme,
      locale: locale.locale,
      debugShowCheckedModeBanner: false,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    AddExpenseScreen(),
    HistoryScreen(),
    AnalyticsScreen(),
    BudgetScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleService>(context);

    return Scaffold(
      body: SafeArea(
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0d1020),
          border: Border(
            top: BorderSide(color: AppColors.surfaceVariant, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: locale.translate('home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.add_circle_outline),
              activeIcon: const Icon(Icons.add_circle),
              label: locale.translate('add'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.list_outlined),
              activeIcon: const Icon(Icons.list),
              label: locale.translate('history'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.pie_chart_outline),
              activeIcon: const Icon(Icons.pie_chart),
              label: locale.translate('analytics'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.track_changes_outlined),
              activeIcon: const Icon(Icons.track_changes),
              label: locale.translate('budget'),
            ),
          ],
        ),
      ),
    );
  }
}
