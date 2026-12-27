import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/models/savings_goal.dart';
import 'package:expense_tracker/models/finance_plans.dart';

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
  Future<List<LoanRecord>> getLoans();
  Future<LoanRecord> saveLoan(LoanRecord loan);
  Future<void> deleteLoan(int id);
  Future<List<DailyBudget>> getDailyBudgets(DateTime from, DateTime to);
  Future<DailyBudget> saveDailyBudget(DailyBudget budget);
  Future<List<MonthlySaving>> getMonthlySavings();
  Future<MonthlySaving> saveMonthlySaving(MonthlySaving saving);
  Future<void> deleteMonthlySaving(int id);
}
