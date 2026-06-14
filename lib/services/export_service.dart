import 'dart:io';

import 'package:csv/csv.dart';
import 'package:expense_tracker/models/financial_transaction.dart';
import 'package:expense_tracker/utils/formatters.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ExportService {
  Future<File> createCsv(List<FinancialTransaction> transactions) async {
    final rows = <List<dynamic>>[
      ['Date', 'Type', 'Category', 'Description', 'Payment method', 'Amount'],
      ...transactions.map(
        (item) => [
          formatDate(item.date),
          item.type.name,
          item.category,
          item.description,
          item.paymentMethod,
          item.amount,
        ],
      ),
    ];
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/ai-expense-report.csv');
    return file.writeAsString(const ListToCsvConverter().convert(rows));
  }

  Future<File> createPdf(
    List<FinancialTransaction> transactions,
    String currency,
  ) async {
    final document = pw.Document();
    final totalExpense = transactions
        .where((item) => item.isExpense)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final totalIncome = transactions
        .where((item) => !item.isExpense)
        .fold<double>(0, (sum, item) => sum + item.amount);
    document.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'AI Expense Tracker Report',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Income: $currency${totalIncome.toStringAsFixed(0)}'),
          pw.Text('Expenses: $currency${totalExpense.toStringAsFixed(0)}'),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Type', 'Category', 'Description', 'Amount'],
            data: transactions
                .map(
                  (item) => [
                    formatDate(item.date),
                    item.type.name,
                    item.category,
                    item.description,
                    '$currency${item.amount.toStringAsFixed(0)}',
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/ai-expense-report.pdf');
    await file.writeAsBytes(await document.save());
    return file;
  }

  Future<void> shareFile(File file) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }
}
