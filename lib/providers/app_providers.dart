import 'package:expense_tracker/database/app_database.dart';
import 'package:expense_tracker/models/finance_summary.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/models/savings_goal.dart';
import 'package:expense_tracker/repositories/finance_repository.dart';
import 'package:expense_tracker/repositories/sqlite_finance_repository.dart';
import 'package:expense_tracker/services/export_service.dart';
import 'package:expense_tracker/services/openai_service.dart';
import 'package:expense_tracker/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);
final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => SqliteFinanceRepository(ref.watch(databaseProvider)),
);
final openAiServiceProvider = Provider<OpenAiService>((ref) => OpenAiService());
final exportServiceProvider = Provider<ExportService>((ref) => ExportService());
final settingsServiceProvider = Provider<SettingsService>(
  (ref) => SettingsService(),
);

final settingsControllerProvider = ChangeNotifierProvider<SettingsController>((
  ref,
) {
  return SettingsController(ref.watch(settingsServiceProvider))..load();
});

final financeControllerProvider = ChangeNotifierProvider<FinanceController>((
  ref,
) {
  return FinanceController(ref.watch(financeRepositoryProvider))..load();
});

class SettingsController extends ChangeNotifier {
  SettingsController(this._service);

  final SettingsService _service;
  ThemeMode themeMode = ThemeMode.system;
  String currency = '₹';
  String displayName = 'John';
  bool remindersEnabled = true;
  bool biometricEnabled = false;

  Future<void> load() async {
    themeMode = await _service.themeMode();
    currency = await _service.currency();
    displayName = await _service.displayName();
    remindersEnabled = await _service.remindersEnabled();
    biometricEnabled = await _service.biometricEnabled();
    notifyListeners();
  }

  Future<void> updateTheme(ThemeMode value) async {
    themeMode = value;
    notifyListeners();
    await _service.setThemeMode(value);
  }

  Future<void> updateCurrency(String value) async {
    currency = value;
    notifyListeners();
    await _service.setCurrency(value);
  }

  Future<void> updateName(String value) async {
    displayName = value.trim().isEmpty ? 'John' : value.trim();
    notifyListeners();
    await _service.setDisplayName(displayName);
  }

  Future<void> updateReminders(bool value) async {
    remindersEnabled = value;
    notifyListeners();
    await _service.setRemindersEnabled(value);
  }

  Future<void> updateBiometrics(bool value) async {
    biometricEnabled = value;
    notifyListeners();
    await _service.setBiometricEnabled(value);
  }
}

class FinanceController extends ChangeNotifier {
  FinanceController(this._repository);

  final FinanceRepository _repository;
  List<FinancialTransaction> transactions = [];
  List<SavingsGoal> goals = [];
  bool loading = true;
  String? error;

  FinanceSummary get summary =>
      FinanceSummary.fromTransactions(transactions, DateTime.now());

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      transactions = await _repository.getTransactions();
      goals = await _repository.getGoals();
      if (transactions.isEmpty) await _seedWelcomeData();
    } catch (exception) {
      error = 'Could not load your local finance data.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> saveTransaction(FinancialTransaction transaction) async {
    final saved = await _repository.saveTransaction(transaction);
    final index = transactions.indexWhere((item) => item.id == saved.id);
    if (index == -1) {
      transactions = [saved, ...transactions];
    } else {
      transactions = [...transactions]..[index] = saved;
    }
    transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  Future<void> deleteTransaction(int id) async {
    await _repository.deleteTransaction(id);
    transactions = transactions.where((item) => item.id != id).toList();
    notifyListeners();
  }

  Future<void> addGoal(SavingsGoal goal) async {
    goals = [...goals, await _repository.saveGoal(goal)];
    notifyListeners();
  }

  Future<void> deleteGoal(int id) async {
    await _repository.deleteGoal(id);
    goals = goals.where((goal) => goal.id != id).toList();
    notifyListeners();
  }

  Future<void> _seedWelcomeData() async {
    final now = DateTime.now();
    final samples = [
      FinancialTransaction(
        amount: 97000,
        category: 'Salary',
        description: 'Monthly salary',
        date: DateTime(now.year, now.month, 1),
        paymentMethod: 'Bank Transfer',
        type: TransactionType.income,
      ),
      FinancialTransaction(
        amount: 12000,
        category: 'Rent',
        description: 'Apartment rent',
        date: DateTime(now.year, now.month, 2),
        paymentMethod: 'Bank Transfer',
        type: TransactionType.expense,
      ),
      FinancialTransaction(
        amount: 2450,
        category: 'Food',
        description: 'Groceries',
        date: DateTime(now.year, now.month, 5),
        paymentMethod: 'UPI',
        type: TransactionType.expense,
      ),
      FinancialTransaction(
        amount: 1800,
        category: 'Travel',
        description: 'Metro and cabs',
        date: DateTime(now.year, now.month, 8),
        paymentMethod: 'UPI',
        type: TransactionType.expense,
      ),
      FinancialTransaction(
        amount: 3200,
        category: 'Shopping',
        description: 'Work essentials',
        date: DateTime(now.year, now.month, 10),
        paymentMethod: 'Credit Card',
        type: TransactionType.expense,
      ),
      FinancialTransaction(
        amount: 1450,
        category: 'Bills',
        description: 'Phone and internet',
        date: DateTime(now.year, now.month, 12),
        paymentMethod: 'Credit Card',
        type: TransactionType.expense,
      ),
    ];
    final saved = <FinancialTransaction>[];
    for (final transaction in samples) {
      saved.add(await _repository.saveTransaction(transaction));
    }
    transactions = saved.reversed.toList();
    goals = [
      await _repository.saveGoal(
        SavingsGoal(
          name: 'Buy a Bike',
          targetAmount: 200000,
          currentAmount: 50000,
          targetDate: DateTime(now.year + 2, 6),
        ),
      ),
    ];
  }
}
