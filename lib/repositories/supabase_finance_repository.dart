import 'package:expense_tracker/models/finance_plans.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/models/savings_goal.dart';
import 'package:expense_tracker/repositories/finance_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseFinanceRepository implements FinanceRepository {
  SupabaseFinanceRepository(this._client);
  final SupabaseClient _client;

  String get _userId {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw StateError('Supabase user session is missing.');
    return id;
  }

  Map<String, Object?> _owned(Map<String, Object?> values) => {
    ...values,
    'user_id': _userId,
  };

  Future<Map<String, Object?>> _save(
    String table,
    int? id,
    Map<String, Object?> values,
  ) async {
    final row = _owned(values);
    if (id == null) {
      return Map<String, Object?>.from(
        await _client.from(table).insert(row).select().single(),
      );
    }
    return Map<String, Object?>.from(
      await _client.from(table).update(row).eq('id', id).select().single(),
    );
  }

  @override
  Future<List<FinancialTransaction>> getTransactions({
    int limit = 200,
    int offset = 0,
    String query = '',
  }) async {
    var request = _client.from('transactions').select();
    final search = query.trim();
    if (search.isNotEmpty) {
      request = request.or(
        'description.ilike.%$search%,category.ilike.%$search%,amount.eq.${double.tryParse(search) ?? -1}',
      );
    }
    final rows = await request
        .order('date', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + limit - 1);
    return rows.map((row) => FinancialTransaction.fromMap(row)).toList();
  }

  @override
  Future<FinancialTransaction> saveTransaction(
    FinancialTransaction item,
  ) async {
    final row = await _save(
      'transactions',
      item.id,
      item.toMap()..remove('id'),
    );
    return FinancialTransaction.fromMap(row);
  }

  @override
  Future<void> deleteTransaction(int id) async =>
      _client.from('transactions').delete().eq('id', id);

  @override
  Future<List<SavingsGoal>> getGoals() async {
    final rows = await _client
        .from('savings_goals')
        .select()
        .order('target_date');
    return rows.map((row) => SavingsGoal.fromMap(row)).toList();
  }

  @override
  Future<SavingsGoal> saveGoal(SavingsGoal goal) async {
    final row = await _save(
      'savings_goals',
      goal.id,
      goal.toMap()..remove('id'),
    );
    return SavingsGoal.fromMap(row);
  }

  @override
  Future<void> deleteGoal(int id) async =>
      _client.from('savings_goals').delete().eq('id', id);

  @override
  Future<List<LoanRecord>> getLoans() async {
    final rows = await _client.from('loans').select().order('created_at');
    return rows.map((row) => LoanRecord.fromMap(row)).toList();
  }

  @override
  Future<LoanRecord> saveLoan(LoanRecord loan) async {
    final row = await _save('loans', loan.id, loan.toMap());
    return LoanRecord.fromMap(row);
  }

  @override
  Future<void> deleteLoan(int id) async =>
      _client.from('loans').delete().eq('id', id);

  @override
  Future<List<DailyBudget>> getDailyBudgets(DateTime from, DateTime to) async {
    final rows = await _client
        .from('daily_budgets')
        .select()
        .gte('budget_date', from.toIso8601String().split('T').first)
        .lte('budget_date', to.toIso8601String().split('T').first)
        .order('budget_date');
    return rows.map((row) => DailyBudget.fromMap(row)).toList();
  }

  @override
  Future<DailyBudget> saveDailyBudget(DailyBudget budget) async {
    final row = _owned(budget.toMap());
    final saved = await _client
        .from('daily_budgets')
        .upsert(row, onConflict: 'user_id,budget_date')
        .select()
        .single();
    return DailyBudget.fromMap(saved);
  }

  @override
  Future<List<MonthlySaving>> getMonthlySavings() async {
    final rows = await _client
        .from('monthly_savings')
        .select()
        .order('month_start');
    return rows.map((row) => MonthlySaving.fromMap(row)).toList();
  }

  @override
  Future<MonthlySaving> saveMonthlySaving(MonthlySaving saving) async {
    if (saving.id != null) {
      final row = await _save('monthly_savings', saving.id, saving.toMap());
      return MonthlySaving.fromMap(row);
    }
    final row = await _client
        .from('monthly_savings')
        .upsert(_owned(saving.toMap()), onConflict: 'user_id,month_start')
        .select()
        .single();
    return MonthlySaving.fromMap(row);
  }

  @override
  Future<void> deleteMonthlySaving(int id) async =>
      _client.from('monthly_savings').delete().eq('id', id);
}
