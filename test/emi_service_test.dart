import 'package:expense_tracker/services/emi_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates a standard reducing-balance EMI', () {
    final result = EmiService.calculate(
      principal: 500000,
      annualInterest: 9,
      years: 5,
    );

    expect(result.monthlyPayment, closeTo(10379, 2));
    expect(result.totalPayment, greaterThan(500000));
    expect(result.totalInterest, closeTo(result.totalPayment - 500000, .01));
  });

  test('handles zero-interest loans', () {
    final result = EmiService.calculate(
      principal: 120000,
      annualInterest: 0,
      years: 1,
    );

    expect(result.monthlyPayment, 10000);
    expect(result.totalInterest, 0);
  });
}
