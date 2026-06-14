import 'dart:math';

class EmiResult {
  const EmiResult({
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalPayment,
  });

  final double monthlyPayment;
  final double totalInterest;
  final double totalPayment;
}

class EmiService {
  static EmiResult calculate({
    required double principal,
    required double annualInterest,
    required int years,
  }) {
    final months = years * 12;
    if (principal <= 0 || months <= 0) {
      return const EmiResult(
        monthlyPayment: 0,
        totalInterest: 0,
        totalPayment: 0,
      );
    }
    final rate = annualInterest / 1200;
    final monthly = rate == 0
        ? principal / months
        : principal *
              rate *
              pow(1 + rate, months) /
              (pow(1 + rate, months) - 1);
    final total = monthly * months;
    return EmiResult(
      monthlyPayment: monthly,
      totalInterest: total - principal,
      totalPayment: total,
    );
  }
}
