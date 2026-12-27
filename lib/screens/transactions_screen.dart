import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/widgets/add_transaction_sheet.dart';
import 'package:expense_tracker/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  var _query = '';
  TransactionType? _filter;

  @override
  Widget build(BuildContext context) {
    final finance = ref.watch(financeControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final normalized = _query.trim().toLowerCase();
    final filtered = finance.transactions.where((item) {
      final matchesType = _filter == null || item.type == _filter;
      final matchesQuery =
          normalized.isEmpty ||
          item.description.toLowerCase().contains(normalized) ||
          item.category.toLowerCase().contains(normalized) ||
          item.amount.toString().contains(normalized);
      return matchesType && matchesQuery;
    }).toList();

    return SafeArea(
      bottom: false,
      child: PageContainer(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transactions',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Search category, amount or description',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _filter == null,
                          onSelected: (_) => setState(() => _filter = null),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Expenses'),
                          selected: _filter == TransactionType.expense,
                          onSelected: (_) =>
                              setState(() => _filter = TransactionType.expense),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Income'),
                          selected: _filter == TransactionType.income,
                          onSelected: (_) =>
                              setState(() => _filter = TransactionType.income),
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.download_rounded, size: 18),
                          label: const Text('Export CSV'),
                          onPressed: () => _export(false),
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(
                            Icons.picture_as_pdf_rounded,
                            size: 18,
                          ),
                          label: const Text('Export PDF'),
                          onPressed: () => _export(true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyState(
                      icon: Icons.receipt_long_rounded,
                      title: 'No transactions found',
                      message: 'Try another search or add a new transaction.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 110),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return TransactionTile(
                          transaction: item,
                          currency: settings.currency,
                          onTap: () =>
                              showTransactionSheet(context, transaction: item),
                          onDelete: () => _delete(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(FinancialTransaction transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text('This will remove “${transaction.description}”.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && transaction.id != null) {
      await ref
          .read(financeControllerProvider)
          .deleteTransaction(transaction.id!);
    }
  }

  Future<void> _export(bool pdf) async {
    try {
      final finance = ref.read(financeControllerProvider);
      final service = ref.read(exportServiceProvider);
      final file = pdf
          ? await service.createPdf(
              finance.transactions,
              ref.read(settingsControllerProvider).currency,
            )
          : await service.createCsv(finance.transactions);
      await service.shareFile(file);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Export failed: $error')));
      }
    }
  }
}
