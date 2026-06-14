import 'package:expense_tracker/models/financial_transaction.dart';

class FinanceSummary {
  const FinanceSummary({
    required this.income,
    required this.expenses,
    required this.categoryTotals,
    required this.dailyTotals,
  });

  final double income;
  final double expenses;
  final Map<String, double> categoryTotals;
  final Map<int, double> dailyTotals;

  double get balance => income - expenses;
  double get savings => balance > 0 ? balance : 0;

  factory FinanceSummary.fromTransactions(
    Iterable<FinancialTransaction> transactions,
    DateTime month,
  ) {
    var income = 0.0;
    var expenses = 0.0;
    final categories = <String, double>{};
    final daily = <int, double>{};

    for (final transaction in transactions) {
      if (transaction.date.year != month.year ||
          transaction.date.month != month.month) {
        continue;
      }
      if (transaction.isExpense) {
        expenses += transaction.amount;
        categories.update(
          transaction.category,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
        daily.update(
          transaction.date.day,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      } else {
        income += transaction.amount;
      }
    }
    return FinanceSummary(
      income: income,
      expenses: expenses,
      categoryTotals: categories,
      dailyTotals: daily,
    );
  }
}
