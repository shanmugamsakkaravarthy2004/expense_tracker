import 'dart:math' as math;

import 'package:expense_tracker/core/constants.dart';
import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/theme/app_theme.dart';
import 'package:expense_tracker/utils/formatters.dart';
import 'package:expense_tracker/widgets/app_widgets.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finance = ref.watch(financeControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final account = ref.watch(accountControllerProvider);
    final summary = finance.summary;

    return SafeArea(
      bottom: false,
      child: PageContainer(
        child: RefreshIndicator(
          onRefresh: finance.load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
                sliver: SliverList.list(
                  children: [
                    if (finance.error != null)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.error_outline),
                          title: Text(finance.error!),
                          trailing: TextButton(
                            onPressed: finance.load,
                            child: const Text('Retry'),
                          ),
                        ),
                      ),
                    _Header(name: account.displayName),
                    const SizedBox(height: 22),
                    _BalanceCard(
                      balance: summary.balance,
                      income: summary.income,
                      expenses: summary.expenses,
                      currency: settings.currency,
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = (constraints.maxWidth - 12) / 2;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: width,
                              child: MetricCard(
                                label: 'Monthly income',
                                value: formatCompactMoney(
                                  summary.income,
                                  symbol: settings.currency,
                                ),
                                icon: Icons.south_west_rounded,
                                color: AppTheme.mint,
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: MetricCard(
                                label: 'Monthly expenses',
                                value: formatCompactMoney(
                                  summary.expenses,
                                  symbol: settings.currency,
                                ),
                                icon: Icons.north_east_rounded,
                                color: const Color(0xFFFF6F91),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 26),
                    const SectionTitle(
                      title: 'Spending overview',
                      subtitle: 'Where your money went this month',
                    ),
                    const SizedBox(height: 12),
                    _ChartsCard(
                      categoryTotals: summary.categoryTotals,
                      dailyTotals: summary.dailyTotals,
                      currency: settings.currency,
                    ),
                    const SizedBox(height: 26),
                    SectionTitle(
                      title: 'Savings goals',
                      subtitle: '${finance.goals.length} active goals',
                    ),
                    const SizedBox(height: 12),
                    if (finance.goals.isEmpty)
                      const Card(
                        child: EmptyState(
                          icon: Icons.flag_rounded,
                          title: 'No goals yet',
                          message: 'Create one from the AI Plan tab.',
                        ),
                      )
                    else
                      ...finance.goals
                          .take(2)
                          .map(
                            (goal) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                          Text(
                                            '${(goal.progress * 100).round()}%',
                                            style: TextStyle(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      LinearProgressIndicator(
                                        value: goal.progress,
                                        borderRadius: BorderRadius.circular(8),
                                        minHeight: 9,
                                      ),
                                      const SizedBox(height: 9),
                                      Text(
                                        '${formatMoney(goal.currentAmount, symbol: settings.currency)} '
                                        'of ${formatMoney(goal.targetAmount, symbol: settings.currency)}',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                    const SizedBox(height: 20),
                    const SectionTitle(
                      title: 'Recent activity',
                      subtitle: 'Your latest transactions',
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: finance.loading
                            ? const Padding(
                                padding: EdgeInsets.all(30),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : Column(
                                children: finance.transactions
                                    .take(5)
                                    .map(
                                      (item) => TransactionTile(
                                        transaction: item,
                                        currency: settings.currency,
                                      ),
                                    )
                                    .toList(),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting,',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                name,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [AppTheme.seed, AppTheme.mint]),
          ),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: Theme.of(context).colorScheme.surface,
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balance,
    required this.income,
    required this.expenses,
    required this.currency,
  });

  final double balance;
  final double income;
  final double expenses;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF25224B), Color(0xFF5951D8), Color(0xFF278F91)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.seed.withValues(alpha: .26),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -58,
              right: -30,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .10),
                    width: 1.2,
                  ),
                ),
              ),
            ),
            Positioned(
              top: -24,
              right: 20,
              child: Container(
                width: 98,
                height: 98,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'TOTAL BALANCE',
                        style: TextStyle(
                          color: Colors.white70,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      Spacer(),
                      Icon(Icons.auto_awesome_rounded, color: Colors.white70),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatMoney(balance, symbol: currency),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _BalanceItem(
                        label: 'Income',
                        value: formatCompactMoney(income, symbol: currency),
                        icon: Icons.arrow_downward_rounded,
                      ),
                      const SizedBox(width: 28),
                      _BalanceItem(
                        label: 'Expenses',
                        value: formatCompactMoney(expenses, symbol: currency),
                        icon: Icons.arrow_upward_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  const _BalanceItem({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 17),
          ),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartsCard extends StatelessWidget {
  const _ChartsCard({
    required this.categoryTotals,
    required this.dailyTotals,
    required this.currency,
  });

  final Map<String, double> categoryTotals;
  final Map<int, double> dailyTotals;
  final String currency;

  @override
  Widget build(BuildContext context) {
    if (categoryTotals.isEmpty) {
      return const Card(
        child: EmptyState(
          icon: Icons.donut_large_rounded,
          title: 'Nothing to chart',
          message: 'Add an expense to see your spending pattern.',
        ),
      );
    }
    final entries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final visibleEntries = entries.length <= 5
        ? entries
        : [
            ...entries.take(4),
            MapEntry(
              'Other',
              entries.skip(4).fold<double>(0, (sum, item) => sum + item.value),
            ),
          ];
    final total = visibleEntries.fold<double>(
      0,
      (sum, item) => sum + item.value,
    );
    final now = DateTime.now();
    final firstDay = math.max(1, now.day - 6);
    final recentDays = List.generate(
      now.day - firstDay + 1,
      (index) => firstDay + index,
    );
    final recentMaximum = recentDays.fold<double>(
      0,
      (maximum, day) => math.max(maximum, dailyTotals[day] ?? 0),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 640;
            final pie = SizedBox(
              height: 220,
              child: Row(
                children: [
                  Expanded(
                    child: PieChart(
                      PieChartData(
                        centerSpaceRadius: 42,
                        sectionsSpace: 3,
                        sections: visibleEntries
                            .map(
                              (item) => PieChartSectionData(
                                value: item.value,
                                color:
                                    categoryColors[item.key] ?? Colors.blueGrey,
                                radius: 34,
                                showTitle: false,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      physics: const NeverScrollableScrollPhysics(),
                      children: visibleEntries
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color:
                                          categoryColors[item.key] ??
                                          Colors.blueGrey,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item.key,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '${(item.value / total * 100).round()}%',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            );
            final bars = SizedBox(
              height: 210,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: math.max(1, recentMaximum * 1.2),
                  alignment: BarChartAlignment.spaceAround,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withValues(alpha: .5),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (value, meta) => Text(
                          formatCompactMoney(value, symbol: currency),
                          style: const TextStyle(fontSize: 9),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) =>
                            Text(value.toInt().toString()),
                      ),
                    ),
                  ),
                  barGroups: recentDays.map((day) {
                    return BarChartGroupData(
                      x: day,
                      barRods: [
                        BarChartRodData(
                          toY: dailyTotals[day] ?? 0,
                          width: 13,
                          borderRadius: BorderRadius.circular(5),
                          gradient: const LinearGradient(
                            colors: [AppTheme.seed, AppTheme.mint],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            );
            if (wide) {
              return Row(
                children: [
                  Expanded(child: pie),
                  const SizedBox(width: 24),
                  Expanded(child: bars),
                ],
              );
            }
            return Column(
              children: [
                pie,
                const Divider(height: 28),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Daily spend · last ${recentDays.length} days of ${DateFormat.MMM().format(now)}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 14),
                bars,
              ],
            );
          },
        ),
      ),
    );
  }
}
