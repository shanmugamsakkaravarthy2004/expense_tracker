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

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finance = ref.watch(financeControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final expenses = finance.transactions
        .where((item) => item.isExpense)
        .toList();
    final summary = finance.summary;
    final sorted = [...expenses]..sort((a, b) => b.amount.compareTo(a.amount));
    final dailyAverage = DateTime.now().day == 0
        ? 0.0
        : summary.expenses / DateTime.now().day;
    final topCategory = summary.categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SafeArea(
      bottom: false,
      child: PageContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
          children: [
            Text(
              'Analytics',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(
              'Your money, made understandable',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 700 ? 4 : 2;
                final width =
                    (constraints.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: width,
                      child: MetricCard(
                        label: 'Daily average',
                        value: formatCompactMoney(
                          dailyAverage,
                          symbol: settings.currency,
                        ),
                        icon: Icons.calendar_today_rounded,
                        color: AppTheme.seed,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: MetricCard(
                        label: 'Top category',
                        value: topCategory.isEmpty
                            ? '—'
                            : topCategory.first.key,
                        icon: Icons.emoji_events_rounded,
                        color: const Color(0xFFFFB648),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: MetricCard(
                        label: 'Highest expense',
                        value: formatCompactMoney(
                          sorted.isEmpty ? 0 : sorted.first.amount,
                          symbol: settings.currency,
                        ),
                        icon: Icons.arrow_upward_rounded,
                        color: const Color(0xFFFF6F91),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: MetricCard(
                        label: 'Savings rate',
                        value: summary.income == 0
                            ? '0%'
                            : '${(summary.savings / summary.income * 100).round()}%',
                        icon: Icons.savings_rounded,
                        color: AppTheme.mint,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            const SectionTitle(
              title: 'Six-month trend',
              subtitle: 'Income compared with expenses',
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 24, 18, 14),
                child: SizedBox(
                  height: 270,
                  child: LineChart(
                    _lineData(context, finance.transactions, settings.currency),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            const SectionTitle(
              title: 'Category comparison',
              subtitle: 'This month’s largest spending areas',
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: topCategory.isEmpty
                    ? const EmptyState(
                        icon: Icons.bar_chart_rounded,
                        title: 'No expense data',
                        message: 'Your category comparison will appear here.',
                      )
                    : Column(
                        children: topCategory.take(7).map((entry) {
                          final max = topCategory.first.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.key,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatMoney(
                                        entry.value,
                                        symbol: settings.currency,
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                LinearProgressIndicator(
                                  value: entry.value / max,
                                  minHeight: 9,
                                  color:
                                      categoryColors[entry.key] ??
                                      AppTheme.seed,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _lineData(
    BuildContext context,
    List<dynamic> transactions,
    String currency,
  ) {
    final now = DateTime.now();
    final income = <FlSpot>[];
    final expense = <FlSpot>[];
    for (var index = 0; index < 6; index++) {
      final month = DateTime(now.year, now.month - 5 + index);
      var monthIncome = 0.0;
      var monthExpense = 0.0;
      for (final item in transactions) {
        if (item.date.year == month.year && item.date.month == month.month) {
          if (item.isExpense) {
            monthExpense += item.amount;
          } else {
            monthIncome += item.amount;
          }
        }
      }
      income.add(FlSpot(index.toDouble(), monthIncome));
      expense.add(FlSpot(index.toDouble(), monthExpense));
    }
    final maxY = math.max(
      1000.0,
      [
        ...income,
        ...expense,
      ].fold<double>(0, (value, item) => math.max(value, item.y)),
    );
    return LineChartData(
      minY: 0,
      maxY: maxY * 1.2,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) => FlLine(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: .5),
        ),
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 46,
            getTitlesWidget: (value, meta) => Text(
              formatCompactMoney(value, symbol: currency),
              style: const TextStyle(fontSize: 9),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final month = DateTime(now.year, now.month - 5 + value.toInt());
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(DateFormat.MMM().format(month)),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: income,
          color: AppTheme.mint,
          barWidth: 4,
          isCurved: true,
          dotData: const FlDotData(show: false),
        ),
        LineChartBarData(
          spots: expense,
          color: const Color(0xFFFF6F91),
          barWidth: 4,
          isCurved: true,
          dotData: const FlDotData(show: false),
        ),
      ],
    );
  }
}
