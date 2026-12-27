import 'package:expense_tracker/models/finance_summary.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/models/finance_plans.dart';
import 'package:expense_tracker/models/savings_goal.dart';
import 'package:expense_tracker/repositories/finance_repository.dart';
import 'package:expense_tracker/repositories/supabase_finance_repository.dart';
import 'package:expense_tracker/services/export_service.dart';
import 'package:expense_tracker/services/openai_service.dart';
import 'package:expense_tracker/services/settings_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => SupabaseFinanceRepository(Supabase.instance.client),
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

final accountControllerProvider = ChangeNotifierProvider<AccountController>(
  (ref) => AccountController(Supabase.instance.client),
);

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
  bool remindersEnabled = true;
  bool biometricEnabled = false;
  bool initialized = false;

  Future<void> load() async {
    themeMode = await _service.themeMode();
    currency = await _service.currency();
    remindersEnabled = await _service.remindersEnabled();
    biometricEnabled = await _service.biometricEnabled();
    initialized = true;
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

class AccountController extends ChangeNotifier {
  AccountController(this._client) {
    _authSubscription = _client.auth.onAuthStateChange.listen((_) {
      unawaited(_loadProfile());
    });
    if (_client.auth.currentUser == null) {
      loading = false;
    } else {
      unawaited(_loadProfile());
    }
  }

  final SupabaseClient _client;
  late final StreamSubscription<AuthState> _authSubscription;
  RealtimeChannel? _profileChannel;
  String? _fullName;
  bool loading = true;
  String? profileError;

  User? get user => _client.auth.currentUser;
  String get email => user?.email ?? '';
  String get displayName {
    final saved = _fullName?.trim();
    if (saved != null && saved.isNotEmpty) return saved;
    final accountEmail = user?.email;
    if (accountEmail != null && accountEmail.contains('@')) {
      return accountEmail.split('@').first;
    }
    return 'Your finances';
  }

  Future<bool> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    loading = true;
    notifyListeners();
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: _emailRedirectTo,
        data: {'full_name': name.trim()},
      );
      if (response.session == null) return false;
      await saveDisplayName(name);
      return true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> resendSignupConfirmation(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
      emailRedirectTo: _emailRedirectTo,
    );
  }

  String? get _emailRedirectTo => kIsWeb ? Uri.base.origin : null;

  Future<void> signIn({required String email, required String password}) async {
    loading = true;
    notifyListeners();
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      await _loadProfile();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> saveDisplayName(String name) async {
    final currentUser = user;
    if (currentUser == null) {
      throw StateError('Sign in before editing your profile.');
    }
    final value = name.trim();
    if (value.isEmpty) throw ArgumentError('Enter your name.');
    await _client.from('profiles').upsert({
      'id': currentUser.id,
      'full_name': value,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'id');
    _fullName = value;
    notifyListeners();
  }

  Future<void> signOut() async => _client.auth.signOut();

  Future<void> _loadProfile() async {
    final currentUser = user;
    if (currentUser == null) {
      _profileChannel?.unsubscribe();
      _profileChannel = null;
      _fullName = null;
      profileError = null;
      loading = false;
      notifyListeners();
      return;
    }
    loading = true;
    notifyListeners();
    try {
      final row = await _client
          .from('profiles')
          .select('full_name')
          .eq('id', currentUser.id)
          .maybeSingle();
      final saved = row?['full_name'] as String?;
      final metadataName = currentUser.userMetadata?['full_name'] as String?;
      _fullName = saved?.trim().isNotEmpty == true
          ? saved
          : (metadataName?.trim().isNotEmpty == true
                ? metadataName
                : currentUser.email?.split('@').first);
      if (row == null && _fullName != null && _fullName!.isNotEmpty) {
        await _client.from('profiles').upsert({
          'id': currentUser.id,
          'full_name': _fullName,
        }, onConflict: 'id');
      }
      profileError = null;
      _subscribeToProfile();
    } catch (_) {
      _fullName = currentUser.email?.split('@').first;
      profileError = 'Could not load your profile from Supabase.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _subscribeToProfile() {
    final currentUser = user;
    if (currentUser == null || _profileChannel != null) return;
    _profileChannel =
        _client
            .channel('profile-${currentUser.id}')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'profiles',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'id',
                value: currentUser.id,
              ),
              callback: (_) => unawaited(_loadProfile()),
            )
          ..subscribe();
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _profileChannel?.unsubscribe();
    super.dispose();
  }
}

class FinanceController extends ChangeNotifier {
  FinanceController(this._repository) {
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      state,
    ) {
      if (state.event == AuthChangeEvent.signedOut) {
        _channel?.unsubscribe();
        _channel = null;
        transactions = [];
        goals = [];
        loans = [];
        dailyBudgets = [];
        monthlySavings = [];
        notifyListeners();
      } else if (state.event == AuthChangeEvent.signedIn && !loading) {
        unawaited(load());
      }
    });
  }

  final FinanceRepository _repository;
  List<FinancialTransaction> transactions = [];
  List<SavingsGoal> goals = [];
  List<LoanRecord> loans = [];
  List<DailyBudget> dailyBudgets = [];
  List<MonthlySaving> monthlySavings = [];
  bool loading = true;
  String? error;
  RealtimeChannel? _channel;
  late final StreamSubscription<AuthState> _authSubscription;
  bool _refreshingRealtime = false;

  FinanceSummary get summary =>
      FinanceSummary.fromTransactions(transactions, DateTime.now());

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      transactions = await _repository.getTransactions(limit: 2147483647);
      goals = await _repository.getGoals();
      loans = await _repository.getLoans();
      final month = DateTime(DateTime.now().year, DateTime.now().month);
      dailyBudgets = await _repository.getDailyBudgets(
        month,
        DateTime(month.year, month.month + 1, 0),
      );
      monthlySavings = await _repository.getMonthlySavings();
      _subscribeToRealtime();
    } catch (exception) {
      error = Supabase.instance.client.auth.currentUser == null
          ? 'Supabase sign-in is unavailable. Enable anonymous sign-ins in Supabase Auth, then retry.'
          : 'Could not load Supabase finance data. Check your connection and database setup.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _subscribeToRealtime() {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id;
    if (userId == null || _channel != null) return;
    final filter = PostgresChangeFilter(
      type: PostgresChangeFilterType.eq,
      column: 'user_id',
      value: userId,
    );
    var channel = client.channel('finance-$userId');
    for (final table in const [
      'transactions',
      'savings_goals',
      'loans',
      'daily_budgets',
      'monthly_savings',
    ]) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: filter,
        callback: (_) => unawaited(_refreshFromRealtime()),
      );
    }
    _channel = channel..subscribe();
  }

  Future<void> _refreshFromRealtime() async {
    if (_refreshingRealtime) return;
    _refreshingRealtime = true;
    try {
      transactions = await _repository.getTransactions(limit: 2147483647);
      goals = await _repository.getGoals();
      loans = await _repository.getLoans();
      final month = DateTime(DateTime.now().year, DateTime.now().month);
      dailyBudgets = await _repository.getDailyBudgets(
        month,
        DateTime(month.year, month.month + 1, 0),
      );
      monthlySavings = await _repository.getMonthlySavings();
      notifyListeners();
    } catch (_) {
      // Keep the current view if a background refresh briefly loses connection.
    } finally {
      _refreshingRealtime = false;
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

  Future<void> saveLoan(LoanRecord loan) async {
    final saved = await _repository.saveLoan(loan);
    final index = loans.indexWhere((item) => item.id == saved.id);
    loans = index < 0 ? [...loans, saved] : [...loans]
      ..[index] = saved;
    notifyListeners();
  }

  Future<void> deleteLoan(int id) async {
    await _repository.deleteLoan(id);
    loans = loans.where((item) => item.id != id).toList();
    notifyListeners();
  }

  Future<void> saveDailyBudget(DailyBudget budget) async {
    final saved = await _repository.saveDailyBudget(budget);
    dailyBudgets = [
      ...dailyBudgets.where((item) => !_sameDay(item.date, saved.date)),
      saved,
    ]..sort((a, b) => a.date.compareTo(b.date));
    notifyListeners();
  }

  Future<void> saveMonthlySaving(MonthlySaving saving) async {
    final saved = await _repository.saveMonthlySaving(saving);
    final index = monthlySavings.indexWhere((item) => item.id == saved.id);
    monthlySavings =
        index < 0 ? [...monthlySavings, saved] : [...monthlySavings]
          ..[index] = saved;
    notifyListeners();
  }

  Future<void> deleteMonthlySaving(int id) async {
    await _repository.deleteMonthlySaving(id);
    monthlySavings = monthlySavings.where((item) => item.id != id).toList();
    notifyListeners();
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void dispose() {
    _authSubscription.cancel();
    _channel?.unsubscribe();
    super.dispose();
  }
}
