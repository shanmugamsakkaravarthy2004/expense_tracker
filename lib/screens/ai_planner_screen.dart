import 'package:expense_tracker/core/result.dart';
import 'package:expense_tracker/models/savings_goal.dart';
import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/services/emi_service.dart';
import 'package:expense_tracker/utils/formatters.dart';
import 'package:expense_tracker/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AiPlannerScreen extends ConsumerWidget {
  const AiPlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ai = ref.watch(openAiServiceProvider);
    final finance = ref.watch(financeControllerProvider);
    return SafeArea(
      bottom: false,
      child: PageContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Financial Planner',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      Text(
                        'Practical guidance built around your numbers',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: (ai.isConfigured ? Colors.green : Colors.orange)
                        .withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    ai.isConfigured ? 'AI online' : 'Offline mode',
                    style: TextStyle(
                      color: ai.isConfigured ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    const Color(0xFF8C7CF0),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      'Turn your salary and spending into a simple, actionable plan.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const SectionTitle(
              title: 'Smart planning',
              subtitle: 'Choose a tool to get started',
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 700 ? 3 : 2;
                final width =
                    (constraints.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _ToolCard(
                      width: width,
                      title: 'Salary planner',
                      subtitle: 'Split your pay wisely',
                      icon: Icons.account_balance_wallet_rounded,
                      color: const Color(0xFF5B5FEF),
                      onTap: () => _salaryPlanner(context, ref),
                    ),
                    _ToolCard(
                      width: width,
                      title: 'Budget builder',
                      subtitle: 'Plan every rupee',
                      icon: Icons.pie_chart_rounded,
                      color: const Color(0xFF23B5D3),
                      onTap: () => _budgetPlanner(context, ref),
                    ),
                    _ToolCard(
                      width: width,
                      title: 'Investments',
                      subtitle: 'Goal-based allocation',
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFF2BB673),
                      onTap: () => _investmentPlanner(context, ref),
                    ),
                    _ToolCard(
                      width: width,
                      title: 'Expense coach',
                      subtitle: 'Find savings patterns',
                      icon: Icons.psychology_alt_rounded,
                      color: const Color(0xFFFFB648),
                      onTap: () => _runAnalysis(context, ref, false),
                    ),
                    _ToolCard(
                      width: width,
                      title: 'Prediction',
                      subtitle: 'Spot overspending early',
                      icon: Icons.query_stats_rounded,
                      color: const Color(0xFFFF6F91),
                      onTap: () => _runAnalysis(context, ref, true),
                    ),
                    _ToolCard(
                      width: width,
                      title: 'EMI calculator',
                      subtitle: 'Know your loan cost',
                      icon: Icons.calculate_rounded,
                      color: const Color(0xFF8C7CF0),
                      onTap: () => _emiPlanner(context, ref),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            SectionTitle(
              title: 'Savings goals',
              subtitle: '${finance.goals.length} goals in progress',
              trailing: IconButton.filledTonal(
                onPressed: () => _addGoal(context, ref),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
            const SizedBox(height: 12),
            if (finance.goals.isEmpty)
              const Card(
                child: EmptyState(
                  icon: Icons.flag_circle_rounded,
                  title: 'Create your first goal',
                  message:
                      'Give your savings a purpose and track the progress.',
                ),
              )
            else
              ...finance.goals.map(
                (goal) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                child: const Icon(Icons.flag_rounded),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      goal.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      '${formatMoney(goal.remaining)} remaining',
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: goal.id == null
                                    ? null
                                    : () => ref
                                          .read(financeControllerProvider)
                                          .deleteGoal(goal.id!),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          LinearProgressIndicator(
                            value: goal.progress,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(goal.progress * 100).round()}% saved • Target ${formatDate(goal.targetDate)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            Text(
              'AI outputs are educational estimates, not legal, tax, or '
              'financial advice. Investment returns are never guaranteed.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _salaryPlanner(BuildContext context, WidgetRef ref) async {
    final salary = TextEditingController(text: '97000');
    final accepted = await _inputDialog(
      context,
      title: 'Salary planner',
      fields: [
        _numberField(salary, 'Monthly salary', Icons.currency_rupee_rounded),
      ],
    );
    if (!accepted || !context.mounted) return;
    await _showAiResult(
      context,
      'Your salary plan',
      ref
          .read(openAiServiceProvider)
          .generateSalaryPlan(double.tryParse(salary.text) ?? 0),
    );
  }

  Future<void> _budgetPlanner(BuildContext context, WidgetRef ref) async {
    final salary = TextEditingController(text: '97000');
    final expenses = TextEditingController(
      text: ref
          .read(financeControllerProvider)
          .summary
          .expenses
          .toStringAsFixed(0),
    );
    final bills = TextEditingController(text: '5000');
    final emis = TextEditingController(text: '0');
    final goal = TextEditingController(text: '15000');
    final accepted = await _inputDialog(
      context,
      title: 'Monthly budget builder',
      fields: [
        _numberField(salary, 'Monthly salary', Icons.payments_rounded),
        _numberField(expenses, 'Current expenses', Icons.shopping_cart_rounded),
        _numberField(bills, 'Recurring bills', Icons.receipt_rounded),
        _numberField(emis, 'EMIs', Icons.account_balance_rounded),
        _numberField(goal, 'Savings goal', Icons.savings_rounded),
      ],
    );
    if (!accepted || !context.mounted) return;
    await _showAiResult(
      context,
      'Suggested monthly budget',
      ref
          .read(openAiServiceProvider)
          .generateBudget(
            salary: double.tryParse(salary.text) ?? 0,
            currentExpenses: double.tryParse(expenses.text) ?? 0,
            recurringBills: double.tryParse(bills.text) ?? 0,
            emis: double.tryParse(emis.text) ?? 0,
            savingsGoal: double.tryParse(goal.text) ?? 0,
          ),
    );
  }

  Future<void> _investmentPlanner(BuildContext context, WidgetRef ref) async {
    final age = TextEditingController(text: '25');
    final salary = TextEditingController(text: '97000');
    final savings = TextEditingController(text: '200000');
    final existing = TextEditingController(text: 'None');
    final goals = TextEditingController(text: 'House, travel, retirement');
    var risk = 'Medium';
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Investment planner'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _numberField(age, 'Age', Icons.cake_rounded),
                  const SizedBox(height: 12),
                  _numberField(
                    salary,
                    'Monthly salary',
                    Icons.payments_rounded,
                  ),
                  const SizedBox(height: 12),
                  _numberField(
                    savings,
                    'Current savings',
                    Icons.savings_rounded,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: risk,
                    decoration: const InputDecoration(
                      labelText: 'Risk appetite',
                    ),
                    items: const ['Low', 'Medium', 'High']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => risk = value!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: existing,
                    decoration: const InputDecoration(
                      labelText: 'Existing investments',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: goals,
                    decoration: const InputDecoration(labelText: 'Goals'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Generate'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true || !context.mounted) return;
    await _showAiResult(
      context,
      'Investment allocation',
      ref
          .read(openAiServiceProvider)
          .generateInvestmentPlan(
            age: int.tryParse(age.text) ?? 25,
            salary: double.tryParse(salary.text) ?? 0,
            savings: double.tryParse(savings.text) ?? 0,
            risk: risk,
            investments: existing.text,
            goals: goals.text,
          ),
    );
  }

  Future<void> _runAnalysis(
    BuildContext context,
    WidgetRef ref,
    bool prediction,
  ) async {
    final transactions = ref.read(financeControllerProvider).transactions;
    final result = prediction
        ? ref.read(openAiServiceProvider).predictSpending(transactions)
        : ref.read(openAiServiceProvider).analyzeExpenses(transactions);
    await _showAiResult(
      context,
      prediction ? 'Spending prediction' : 'Expense analysis',
      result,
    );
  }

  Future<void> _emiPlanner(BuildContext context, WidgetRef ref) async {
    final loan = TextEditingController(text: '500000');
    final interest = TextEditingController(text: '9');
    final years = TextEditingController(text: '5');
    final accepted = await _inputDialog(
      context,
      title: 'EMI calculator',
      fields: [
        _numberField(loan, 'Loan amount', Icons.currency_rupee_rounded),
        _numberField(interest, 'Annual interest %', Icons.percent_rounded),
        _numberField(years, 'Years', Icons.calendar_month_rounded),
      ],
    );
    if (!accepted || !context.mounted) return;
    final result = EmiService.calculate(
      principal: double.tryParse(loan.text) ?? 0,
      annualInterest: double.tryParse(interest.text) ?? 0,
      years: int.tryParse(years.text) ?? 0,
    );
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your EMI estimate'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ResultRow('Monthly EMI', formatMoney(result.monthlyPayment)),
            _ResultRow('Total interest', formatMoney(result.totalInterest)),
            _ResultRow('Total payment', formatMoney(result.totalPayment)),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _addGoal(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final target = TextEditingController();
    final current = TextEditingController(text: '0');
    final accepted = await _inputDialog(
      context,
      title: 'New savings goal',
      fields: [
        TextField(
          controller: name,
          decoration: const InputDecoration(
            labelText: 'Goal name',
            prefixIcon: Icon(Icons.flag_rounded),
          ),
        ),
        _numberField(target, 'Target amount', Icons.currency_rupee_rounded),
        _numberField(current, 'Already saved', Icons.savings_rounded),
      ],
    );
    if (!accepted || name.text.trim().isEmpty) return;
    await ref
        .read(financeControllerProvider)
        .addGoal(
          SavingsGoal(
            name: name.text.trim(),
            targetAmount: double.tryParse(target.text) ?? 0,
            currentAmount: double.tryParse(current.text) ?? 0,
            targetDate: DateTime.now().add(const Duration(days: 730)),
          ),
        );
  }

  TextField _numberField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }

  Future<bool> _inputDialog(
    BuildContext context, {
    required String title,
    required List<Widget> fields,
  }) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0; index < fields.length; index++) ...[
                  fields[index],
                  if (index != fields.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return accepted ?? false;
  }

  Future<void> _showAiResult(
    BuildContext context,
    String title,
    Future<Result<String>> resultFuture,
  ) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    final result = await resultFuture;
    if (!context.mounted) return;
    Navigator.pop(context);
    final text = switch (result) {
      Success(value: final value) => value,
      Failure(message: final message) => message,
    };
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .72,
        minChildSize: .45,
        maxChildSize: .92,
        builder: (context, controller) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
          child: ListView(
            controller: controller,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SelectableText(
                text,
                style: const TextStyle(fontSize: 16, height: 1.55),
              ),
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Educational guidance only. Consider a SEBI-registered '
                    'investment adviser for decisions involving your money.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final double width;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 160,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color),
                ),
                const Spacer(),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
