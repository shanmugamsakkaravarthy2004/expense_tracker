import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/models/savings_goal.dart';

abstract interface class FinanceRepository {
  Future<List<FinancialTransaction>> getTransactions({
    int limit = 200,
    int offset = 0,
    String query = '',
  });
  Future<FinancialTransaction> saveTransaction(
    FinancialTransaction transaction,
  );
  Future<void> deleteTransaction(int id);
  Future<List<SavingsGoal>> getGoals();
  Future<SavingsGoal> saveGoal(SavingsGoal goal);
  Future<void> deleteGoal(int id);
}
