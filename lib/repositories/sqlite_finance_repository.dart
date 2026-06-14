import 'package:expense_tracker/database/app_database.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/models/savings_goal.dart';
import 'package:expense_tracker/repositories/finance_repository.dart';

class SqliteFinanceRepository implements FinanceRepository {
  SqliteFinanceRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<FinancialTransaction>> getTransactions({
    int limit = 200,
    int offset = 0,
    String query = '',
  }) async {
    final db = await _database.database;
    final normalized = query.trim();
    final rows = await db.query(
      'transactions',
      where: normalized.isEmpty
          ? null
          : '(description LIKE ? OR category LIKE ? OR CAST(amount AS TEXT) LIKE ?)',
      whereArgs: normalized.isEmpty ? null : List.filled(3, '%$normalized%'),
      orderBy: 'date DESC, id DESC',
      limit: limit,
      offset: offset,
    );
    return rows.map(FinancialTransaction.fromMap).toList();
  }

  @override
  Future<FinancialTransaction> saveTransaction(
    FinancialTransaction transaction,
  ) async {
    final db = await _database.database;
    final values = transaction.toMap()..remove('id');
    if (transaction.id == null) {
      final id = await db.insert('transactions', values);
      return transaction.copyWith(id: id);
    }
    await db.update(
      'transactions',
      values,
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
    return transaction;
  }

  @override
  Future<void> deleteTransaction(int id) async {
    final db = await _database.database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<SavingsGoal>> getGoals() async {
    final db = await _database.database;
    final rows = await db.query('savings_goals', orderBy: 'target_date');
    return rows.map(SavingsGoal.fromMap).toList();
  }

  @override
  Future<SavingsGoal> saveGoal(SavingsGoal goal) async {
    final db = await _database.database;
    final values = goal.toMap()..remove('id');
    final id = await db.insert('savings_goals', values);
    return SavingsGoal(
      id: id,
      name: goal.name,
      targetAmount: goal.targetAmount,
      currentAmount: goal.currentAmount,
      targetDate: goal.targetDate,
    );
  }

  @override
  Future<void> deleteGoal(int id) async {
    final db = await _database.database;
    await db.delete('savings_goals', where: 'id = ?', whereArgs: [id]);
  }
}
