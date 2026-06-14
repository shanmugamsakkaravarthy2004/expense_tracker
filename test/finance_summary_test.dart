import 'package:expense_tracker/models/finance_summary.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('summarizes income, expenses and categories for selected month', () {
    final month = DateTime(2026, 6);
    final summary = FinanceSummary.fromTransactions([
      FinancialTransaction(
        amount: 100000,
        category: 'Salary',
        description: 'Salary',
        date: DateTime(2026, 6, 1),
        paymentMethod: 'Bank Transfer',
        type: TransactionType.income,
      ),
      FinancialTransaction(
        amount: 12000,
        category: 'Rent',
        description: 'Rent',
        date: DateTime(2026, 6, 2),
        paymentMethod: 'Bank Transfer',
        type: TransactionType.expense,
      ),
      FinancialTransaction(
        amount: 2000,
        category: 'Food',
        description: 'Food',
        date: DateTime(2026, 5, 30),
        paymentMethod: 'UPI',
        type: TransactionType.expense,
      ),
    ], month);

    expect(summary.income, 100000);
    expect(summary.expenses, 12000);
    expect(summary.balance, 88000);
    expect(summary.categoryTotals, {'Rent': 12000});
  });
}
