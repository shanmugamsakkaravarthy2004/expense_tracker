import 'dart:async';
import 'dart:convert';

import 'package:expense_tracker/core/result.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:http/http.dart' as http;

class OpenAiService {
  OpenAiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _apiKey = String.fromEnvironment('OPENAI_API_KEY');
  static const _model = String.fromEnvironment(
    'OPENAI_MODEL',
    defaultValue: 'gpt-5.5',
  );
  static final _endpoint = Uri.parse('https://api.openai.com/v1/responses');

  bool get isConfigured => _apiKey.isNotEmpty;

  Future<Result<String>> generateSalaryPlan(double salary) {
    return _generate(
      'Create a practical monthly salary plan for an Indian user earning '
      '₹${salary.toStringAsFixed(0)}. Include needs, wants, savings, emergency '
      'fund, investments, and estimated monthly savings with rupee amounts and '
      'percentages. Keep it concise and account for Indian household realities.',
      fallback: _salaryFallback(salary),
    );
  }

  Future<Result<String>> generateBudget({
    required double salary,
    required double currentExpenses,
    required double recurringBills,
    required double emis,
    required double savingsGoal,
  }) {
    return _generate(
      'Build an Indian monthly budget. Salary: ₹$salary; current expenses: '
      '₹$currentExpenses; recurring bills: ₹$recurringBills; EMIs: ₹$emis; '
      'savings goal: ₹$savingsGoal. Return a clear category-by-category plan, '
      'savings, investments, and remaining buffer. Never imply guaranteed returns.',
      fallback: _budgetFallback(salary, emis, savingsGoal),
    );
  }

  Future<Result<String>> generateInvestmentPlan({
    required int age,
    required double salary,
    required double savings,
    required String risk,
    required String investments,
    required String goals,
  }) {
    return _generate(
      'Suggest an educational investment allocation for an Indian resident. '
      'Age: $age; monthly salary: ₹$salary; current savings: ₹$savings; '
      'risk appetite: $risk; existing investments: $investments; goals: $goals. '
      'Give a monthly allocation, rationale, emergency fund priority, and a '
      'conservative illustrative 10-year range. Include a financial-advice disclaimer.',
      fallback: _investmentFallback(salary, risk),
    );
  }

  Future<Result<String>> analyzeExpenses(
    List<FinancialTransaction> transactions,
  ) {
    final expenses = transactions
        .where((item) => item.isExpense)
        .take(80)
        .map(
          (item) =>
              '${item.date.toIso8601String().split('T').first}, '
              '${item.category}, ₹${item.amount}, ${item.description}',
        )
        .join('\n');
    return _generate(
      'Analyze these recent Indian household expenses. Identify category '
      'patterns, likely overspending, expected end-of-month spending, and three '
      'specific savings opportunities. Be non-judgmental and concise.\n$expenses',
      fallback: _analysisFallback(transactions),
    );
  }

  Future<Result<String>> predictSpending(
    List<FinancialTransaction> transactions,
  ) => analyzeExpenses(transactions);

  Future<Result<String>> _generate(
    String input, {
    required String fallback,
  }) async {
    if (!isConfigured) {
      return Success(
        '$fallback\n\nOffline estimate • Add OPENAI_API_KEY for AI.',
      );
    }

    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final response = await _client
            .post(
              _endpoint,
              headers: {
                'Authorization': 'Bearer $_apiKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': _model,
                'instructions':
                    'You are a careful personal finance planning assistant for '
                    'India. Use INR, explain assumptions, protect user privacy, '
                    'and state that output is educational, not financial advice.',
                'input': input,
                'max_output_tokens': 900,
              }),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body) as Map<String, dynamic>;
          final text = _extractText(decoded);
          if (text != null && text.trim().isNotEmpty) {
            return Success(text.trim());
          }
          return const Failure('OpenAI returned an empty response.');
        }
        if (response.statusCode == 429 || response.statusCode >= 500) {
          await Future<void>.delayed(Duration(seconds: 1 << attempt));
          continue;
        }
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final error = body['error'] as Map<String, dynamic>?;
        return Failure(
          error?['message'] as String? ?? 'OpenAI request failed.',
        );
      } on TimeoutException {
        if (attempt == 2) return const Failure('The AI request timed out.');
      } on FormatException {
        return const Failure('OpenAI returned an invalid response.');
      } catch (_) {
        if (attempt == 2) return const Failure('Unable to reach OpenAI.');
      }
    }
    return const Failure('AI service is temporarily unavailable.');
  }

  String? _extractText(Map<String, dynamic> response) {
    final output = response['output'] as List<dynamic>?;
    if (output == null) return null;
    final parts = <String>[];
    for (final item in output.whereType<Map<String, dynamic>>()) {
      final content = item['content'] as List<dynamic>?;
      if (content == null) continue;
      for (final part in content.whereType<Map<String, dynamic>>()) {
        if (part['type'] == 'output_text' && part['text'] is String) {
          parts.add(part['text'] as String);
        }
      }
    }
    return parts.join('\n');
  }

  String _salaryFallback(double salary) {
    String line(String label, double percent) =>
        '$label\n₹${(salary * percent).round()} (${(percent * 100).round()}%)';
    return [
      'Recommended Plan',
      line('Needs', .50),
      line('Wants', .20),
      line('Savings', .20),
      line('Emergency Fund', .05),
      line('Investments', .05),
      'Estimated Monthly Savings: ₹${(salary * .25).round()}',
    ].join('\n\n');
  }

  String _budgetFallback(double salary, double emis, double savingsGoal) {
    final available = (salary - emis - savingsGoal).clamp(0, salary);
    return 'Suggested Monthly Budget\n\n'
        'Housing & bills: ₹${(available * .40).round()}\n'
        'Food: ₹${(available * .20).round()}\n'
        'Transport: ₹${(available * .10).round()}\n'
        'Lifestyle: ₹${(available * .10).round()}\n'
        'Savings goal: ₹${savingsGoal.round()}\n'
        'EMIs: ₹${emis.round()}\n'
        'Buffer: ₹${(available * .20).round()}';
  }

  String _investmentFallback(double salary, String risk) {
    final amount = salary * .15;
    final equity = risk == 'High' ? 60 : (risk == 'Low' ? 25 : 45);
    return 'Illustrative monthly investment: ₹${amount.round()}\n\n'
        '$equity% diversified index funds\n'
        '${25 - (equity - 25) ~/ 4}% debt funds / fixed income\n'
        '15% gold ETF\n'
        '20% emergency fund until 6 months of expenses\n\n'
        'Educational estimate only. Consult a SEBI-registered adviser before investing.';
  }

  String _analysisFallback(List<FinancialTransaction> transactions) {
    final expenses = transactions.where((item) => item.isExpense).toList();
    final total = expenses.fold<double>(0, (sum, item) => sum + item.amount);
    final categories = <String, double>{};
    for (final item in expenses) {
      categories.update(
        item.category,
        (value) => value + item.amount,
        ifAbsent: () => item.amount,
      );
    }
    final top = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topText = top.isEmpty
        ? 'No expense data yet.'
        : '${top.first.key} is your top category at ₹${top.first.value.round()}.';
    return 'Spending snapshot\n\nTotal tracked expenses: ₹${total.round()}\n'
        '$topText\n\nReview your top two categories and set a weekly cap. '
        'A 10% reduction could save about ₹${(total * .1).round()}.';
  }
}
