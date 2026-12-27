import 'package:expense_tracker/models/finance_plans.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/models/savings_goal.dart';
import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/screens/ai_planner_screen.dart';
import 'package:expense_tracker/utils/formatters.dart';
import 'package:expense_tracker/widgets/app_widgets.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});
  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final finance = ref.watch(financeControllerProvider);
    final currency = ref.watch(settingsControllerProvider).currency;
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final budgets = {
      for (final item in finance.dailyBudgets) item.date.day: item.amount,
    };
    final expenses = <int, double>{};
    for (final item in finance.transactions.where(
      (t) =>
          t.type == TransactionType.expense &&
          t.date.year == now.year &&
          t.date.month == now.month,
    )) {
      expenses.update(
        item.date.day,
        (value) => value + item.amount,
        ifAbsent: () => item.amount,
      );
    }
    var cumulative = 0.0;
    final dailyRows = <_DailyRow>[];
    for (var day = 1; day <= now.day; day++) {
      final budget = budgets[day] ?? 0;
      final spent = expenses[day] ?? 0;
      final saved = budget - spent;
      cumulative += saved;
      dailyRows.add(_DailyRow(day, budget, spent, saved, cumulative));
    }
    final maxCumulative = dailyRows.fold<double>(
      0,
      (maxValue, row) => math.max(maxValue, row.cumulative),
    );
    final minCumulative = dailyRows.fold<double>(
      0,
      (minValue, row) => math.min(minValue, row.cumulative),
    );
    final thisMonthSaving = finance.monthlySavings
        .where((s) => s.month.year == now.year && s.month.month == now.month)
        .fold<double>(0, (total, item) => total + item.amount);
    final monthLabels = DateFormat('MMMM yyyy').format(monthStart);

    return SafeArea(
      bottom: false,
      child: PageContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Money plans',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'AI planner',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AiPlannerScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Loans, monthly savings, and a daily spending plan',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  label: Text('Daily budget'),
                  icon: Icon(Icons.today_rounded),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('Loans'),
                  icon: Icon(Icons.account_balance_rounded),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text('Savings'),
                  icon: Icon(Icons.savings_rounded),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (value) => setState(() => _tab = value.first),
            ),
            const SizedBox(height: 16),
            if (_tab == 0) ...[
              Row(
                children: [
                  Expanded(
                    child: _PlanMetric(
                      label: 'Monthly daily-budget balance',
                      value: formatMoney(cumulative, symbol: currency),
                      icon: Icons.stacked_line_chart_rounded,
                      color: cumulative >= 0 ? Colors.teal : Colors.deepOrange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PlanMetric(
                      label: 'Budgeted days',
                      value: '${budgets.length}/$daysInMonth',
                      icon: Icons.calendar_month_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily cumulative saving',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Budget less expenses, accumulated from the 1st through today • $monthLabels',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 165,
                        child: dailyRows.every((e) => e.budget == 0)
                            ? const Center(
                                child: Text(
                                  'Add daily budgets to see your progress',
                                ),
                              )
                            : BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceAround,
                                  minY: math.min(0, minCumulative * 1.15),
                                  maxY: math.max(1, maxCumulative * 1.15),
                                  gridData: const FlGridData(show: false),
                                  borderData: FlBorderData(show: false),
                                  titlesData: FlTitlesData(
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 42,
                                        getTitlesWidget: (value, _) => Text(
                                          formatCompactMoney(
                                            value,
                                            symbol: currency,
                                          ),
                                          style: const TextStyle(fontSize: 9),
                                        ),
                                      ),
                                    ),
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 26,
                                        interval: 5,
                                        getTitlesWidget: (v, _) => Text(
                                          '${v.toInt()}',
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      ),
                                    ),
                                  ),
                                  barGroups: dailyRows
                                      .map(
                                        (e) => BarChartGroupData(
                                          x: e.day,
                                          barRods: [
                                            BarChartRodData(
                                              toY: e.cumulative,
                                              color: e.cumulative >= 0
                                                  ? Colors.teal
                                                  : Colors.deepOrange,
                                              width: 9,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ],
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _dailyBudget(context, currency),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Set a daily budget'),
              ),
              const SizedBox(height: 8),
              const SectionTitle(
                title: 'Daily breakdown',
                subtitle: 'Per day budget, spending, and cumulative balance',
              ),
              const SizedBox(height: 8),
              if (dailyRows.where((e) => e.budget > 0).isEmpty)
                const Card(
                  child: EmptyState(
                    icon: Icons.calendar_today_rounded,
                    title: 'No daily budgets yet',
                    message:
                        'Set a budget to start tracking your daily balance.',
                  ),
                )
              else
                ...dailyRows
                    .where((e) => e.budget > 0)
                    .toList()
                    .reversed
                    .take(12)
                    .map(
                      (row) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(child: Text('${row.day}')),
                          title: Text(
                            DateFormat(
                              'EEE, MMM d',
                            ).format(DateTime(now.year, now.month, row.day)),
                          ),
                          subtitle: Text(
                            'Budget ${formatMoney(row.budget, symbol: currency)} · Spent ${formatMoney(row.spent, symbol: currency)}',
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${row.saved >= 0 ? '+' : ''}${formatMoney(row.saved, symbol: currency)}',
                                style: TextStyle(
                                  color: row.saved >= 0
                                      ? Colors.teal
                                      : Colors.deepOrange,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'running ${formatMoney(row.cumulative, symbol: currency)}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ] else if (_tab == 1) ...[
              Row(
                children: [
                  Expanded(
                    child: _PlanMetric(
                      label: 'I owe',
                      value: formatMoney(
                        finance.loans
                            .where((loan) => loan.kind == 'I owe')
                            .fold<double>(0, (sum, loan) => sum + loan.balance),
                        symbol: currency,
                      ),
                      icon: Icons.south_west_rounded,
                      color: Colors.deepOrange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PlanMetric(
                      label: 'Owed to me',
                      value: formatMoney(
                        finance.loans
                            .where((loan) => loan.kind == 'Owed to me')
                            .fold<double>(0, (sum, loan) => sum + loan.balance),
                        symbol: currency,
                      ),
                      icon: Icons.north_east_rounded,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _loanDialog(context, currency),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add a loan'),
              ),
              const SizedBox(height: 14),
              if (finance.loans.isEmpty)
                const Card(
                  child: EmptyState(
                    icon: Icons.account_balance_rounded,
                    title: 'No loans tracked',
                    message:
                        'Add money you borrowed or lent, then keep its balance and due date here.',
                  ),
                )
              else
                ...finance.loans.map(
                  (loan) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                child: Icon(
                                  loan.kind == 'I owe'
                                      ? Icons.south_west_rounded
                                      : Icons.north_east_rounded,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      loan.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      '${loan.kind} · ${loan.interestRate.toStringAsFixed(1)}% interest',
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: loan.id == null
                                    ? null
                                    : () => finance.deleteLoan(loan.id!),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: loan.principal == 0
                                ? 0
                                : (1 - loan.balance / loan.principal).clamp(
                                    0,
                                    1,
                                  ),
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${formatMoney(loan.balance, symbol: currency)} remaining',
                                ),
                              ),
                              Text(
                                'of ${formatMoney(loan.principal, symbol: currency)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          if (loan.dueDate != null)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Due ${formatDate(loan.dueDate!)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ] else ...[
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.savings_rounded),
                  title: const Text(
                    'Monthly savings',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    'Separate from the daily budget balance · $monthLabels',
                  ),
                  trailing: Text(
                    formatMoney(thisMonthSaving, symbol: currency),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _monthlySaving(context, currency),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Record monthly saving'),
              ),
              const SizedBox(height: 18),
              SectionTitle(
                title: 'Savings goals',
                subtitle: 'Longer term targets and progress',
                trailing: IconButton.filledTonal(
                  onPressed: () => _goalDialog(context),
                  icon: const Icon(Icons.add_rounded),
                ),
              ),
              const SizedBox(height: 8),
              if (finance.goals.isEmpty)
                const Card(
                  child: EmptyState(
                    icon: Icons.flag_rounded,
                    title: 'No savings goals yet',
                    message:
                        'Savings goals stay separate from monthly savings and daily-budget savings.',
                  ),
                )
              else
                ...finance.goals.map(
                  (goal) => Card(
                    margin: const EdgeInsets.only(bottom: 9),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  goal.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text('${(goal.progress * 100).round()}%'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: goal.progress,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${formatMoney(goal.currentAmount, symbol: currency)} of ${formatMoney(goal.targetAmount, symbol: currency)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              const SectionTitle(
                title: 'Monthly records',
                subtitle: 'This does not affect daily cumulative savings',
              ),
              const SizedBox(height: 8),
              ...finance.monthlySavings.reversed.map(
                (saving) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.savings_outlined),
                    title: Text(DateFormat('MMMM yyyy').format(saving.month)),
                    subtitle: Text(
                      saving.note.isEmpty ? 'Monthly saving' : saving.note,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatMoney(saving.amount, symbol: currency),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          onPressed: saving.id == null
                              ? null
                              : () => finance.deleteMonthlySaving(saving.id!),
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _dailyBudget(BuildContext context, String currency) async {
    final now = DateTime.now();
    var date = now;
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(now.year, now.month),
      lastDate: DateTime(now.year, now.month + 1, 0),
    );
    if (picked == null || !context.mounted) return;
    date = picked;
    final controller = TextEditingController();
    final amount = await _amountDialog(
      context,
      'Daily budget · ${DateFormat('MMM d').format(date)}',
      controller,
      currency,
    );
    if (amount != null) {
      await ref
          .read(financeControllerProvider)
          .saveDailyBudget(DailyBudget(date: date, amount: amount));
    }
  }

  Future<void> _monthlySaving(BuildContext context, String currency) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    final amount = await _amountDialog(
      context,
      'Monthly saving',
      amountController,
      currency,
      extra: TextField(
        controller: noteController,
        decoration: const InputDecoration(labelText: 'Note (optional)'),
      ),
    );
    if (amount != null) {
      final now = DateTime.now();
      final existing = ref
          .read(financeControllerProvider)
          .monthlySavings
          .where(
            (item) =>
                item.month.year == now.year && item.month.month == now.month,
          )
          .firstOrNull;
      await ref
          .read(financeControllerProvider)
          .saveMonthlySaving(
            MonthlySaving(
              id: existing?.id,
              month: now,
              amount: amount,
              note: noteController.text.trim(),
            ),
          );
    }
  }

  Future<void> _goalDialog(BuildContext context) async {
    final name = TextEditingController();
    final target = TextEditingController();
    final current = TextEditingController(text: '0');
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create savings goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Goal name'),
            ),
            TextField(
              controller: target,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target amount'),
            ),
            TextField(
              controller: current,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Already saved'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != true) return;
    final goalTarget = double.tryParse(target.text) ?? 0;
    final alreadySaved = double.tryParse(current.text) ?? 0;
    if (name.text.trim().isEmpty || goalTarget <= 0 || alreadySaved < 0) return;
    await ref
        .read(financeControllerProvider)
        .addGoal(
          SavingsGoal(
            name: name.text.trim(),
            targetAmount: goalTarget,
            currentAmount: alreadySaved,
            targetDate: DateTime.now().add(const Duration(days: 365)),
          ),
        );
  }

  Future<void> _loanDialog(BuildContext context, String currency) async {
    final name = TextEditingController();
    final principal = TextEditingController();
    final balance = TextEditingController();
    final rate = TextEditingController(text: '0');
    var kind = 'I owe';
    DateTime? dueDate;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add a loan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: kind,
                  decoration: const InputDecoration(labelText: 'Direction'),
                  items: const [
                    DropdownMenuItem(
                      value: 'I owe',
                      child: Text('I owe this money'),
                    ),
                    DropdownMenuItem(
                      value: 'Owed to me',
                      child: Text('Owed to me'),
                    ),
                  ],
                  onChanged: (value) => setState(() => kind = value!),
                ),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Loan name / lender',
                  ),
                ),
                TextField(
                  controller: principal,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Original amount',
                    prefixText: '$currency ',
                  ),
                ),
                TextField(
                  controller: balance,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Remaining balance',
                    prefixText: '$currency ',
                  ),
                ),
                TextField(
                  controller: rate,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Annual interest %',
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dueDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) setState(() => dueDate = picked);
                  },
                  icon: const Icon(Icons.event_rounded),
                  label: Text(
                    dueDate == null
                        ? 'Add due date (optional)'
                        : 'Due ${formatDate(dueDate!)}',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;
    final p = double.tryParse(principal.text) ?? 0;
    final b = double.tryParse(balance.text) ?? p;
    if (name.text.trim().isEmpty || p <= 0 || b < 0) return;
    await ref
        .read(financeControllerProvider)
        .saveLoan(
          LoanRecord(
            name: name.text.trim(),
            kind: kind,
            principal: p,
            balance: b,
            interestRate: double.tryParse(rate.text) ?? 0,
            dueDate: dueDate,
          ),
        );
  }

  Future<double?> _amountDialog(
    BuildContext context,
    String title,
    TextEditingController controller,
    String currency, {
    Widget? extra,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '$currency ',
              ),
            ),
            ?extra,
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != true) return null;
    final value = double.tryParse(controller.text);
    return value != null && value > 0 ? value : null;
  }
}

class _DailyRow {
  const _DailyRow(
    this.day,
    this.budget,
    this.spent,
    this.saved,
    this.cumulative,
  );
  final int day;
  final double budget, spent, saved, cumulative;
}

class _PlanMetric extends StatelessWidget {
  const _PlanMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 9),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}
