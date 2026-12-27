import 'package:expense_tracker/screens/analytics_screen.dart';
import 'package:expense_tracker/screens/dashboard_screen.dart';
import 'package:expense_tracker/screens/plans_screen.dart';
import 'package:expense_tracker/screens/settings_screen.dart';
import 'package:expense_tracker/screens/transactions_screen.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/widgets/add_transaction_sheet.dart';
import 'package:flutter/material.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _index = 0;

  static const _screens = [
    DashboardScreen(),
    TransactionsScreen(),
    PlansScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      floatingActionButton: _index <= 1
          ? FloatingActionButton.extended(
              heroTag: 'add-transaction',
              onPressed: _chooseTransactionType,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add expense / income'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_rounded),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_rounded),
            label: 'Money plans',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Future<void> _chooseTransactionType() async {
    final type = await showModalBottomSheet<TransactionType>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.north_east_rounded),
              ),
              title: const Text('Add expense'),
              subtitle: const Text('Purchase, bill, rent, and more'),
              onTap: () => Navigator.pop(context, TransactionType.expense),
            ),
            ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.south_west_rounded),
              ),
              title: const Text('Add income or salary'),
              subtitle: const Text('Salary, freelance, bonus, and more'),
              onTap: () => Navigator.pop(context, TransactionType.income),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (type != null && mounted) {
      await showTransactionSheet(context, initialType: type);
    }
  }
}
