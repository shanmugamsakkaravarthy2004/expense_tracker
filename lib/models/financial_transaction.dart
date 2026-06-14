enum TransactionType { expense, income }

class FinancialTransaction {
  const FinancialTransaction({
    this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.paymentMethod,
    required this.type,
  });

  final int? id;
  final double amount;
  final String category;
  final String description;
  final DateTime date;
  final String paymentMethod;
  final TransactionType type;

  bool get isExpense => type == TransactionType.expense;

  Map<String, Object?> toMap() => {
    'id': id,
    'amount': amount,
    'category': category,
    'description': description,
    'date': date.toIso8601String(),
    'payment_method': paymentMethod,
    'type': type.name,
  };

  factory FinancialTransaction.fromMap(Map<String, Object?> map) {
    return FinancialTransaction(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      description: map['description'] as String,
      date: DateTime.parse(map['date'] as String),
      paymentMethod: map['payment_method'] as String,
      type: TransactionType.values.byName(map['type'] as String),
    );
  }

  FinancialTransaction copyWith({
    int? id,
    double? amount,
    String? category,
    String? description,
    DateTime? date,
    String? paymentMethod,
    TransactionType? type,
  }) {
    return FinancialTransaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      type: type ?? this.type,
    );
  }
}
