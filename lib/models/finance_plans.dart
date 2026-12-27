class LoanRecord {
  const LoanRecord({
    this.id,
    required this.name,
    required this.kind,
    required this.principal,
    required this.balance,
    required this.interestRate,
    required this.dueDate,
  });

  final int? id;
  final String name;
  final String kind;
  final double principal;
  final double balance;
  final double interestRate;
  final DateTime? dueDate;

  Map<String, Object?> toMap() => {
    'name': name,
    'kind': kind,
    'principal': principal,
    'balance': balance,
    'interest_rate': interestRate,
    'due_date': dueDate?.toIso8601String().split('T').first,
  };

  factory LoanRecord.fromMap(Map<String, Object?> map) => LoanRecord(
    id: (map['id'] as num?)?.toInt(),
    name: map['name'] as String,
    kind: map['kind'] as String,
    principal: (map['principal'] as num).toDouble(),
    balance: (map['balance'] as num).toDouble(),
    interestRate: (map['interest_rate'] as num?)?.toDouble() ?? 0,
    dueDate: map['due_date'] == null
        ? null
        : DateTime.parse(map['due_date'] as String),
  );
}

class DailyBudget {
  const DailyBudget({this.id, required this.date, required this.amount});
  final int? id;
  final DateTime date;
  final double amount;

  Map<String, Object?> toMap() => {
    'budget_date': date.toIso8601String().split('T').first,
    'amount': amount,
  };

  factory DailyBudget.fromMap(Map<String, Object?> map) => DailyBudget(
    id: (map['id'] as num?)?.toInt(),
    date: DateTime.parse(map['budget_date'] as String),
    amount: (map['amount'] as num).toDouble(),
  );
}

class MonthlySaving {
  const MonthlySaving({
    this.id,
    required this.month,
    required this.amount,
    this.note = '',
  });
  final int? id;
  final DateTime month;
  final double amount;
  final String note;

  Map<String, Object?> toMap() => {
    'month_start': DateTime(
      month.year,
      month.month,
    ).toIso8601String().split('T').first,
    'amount': amount,
    'note': note,
  };

  factory MonthlySaving.fromMap(Map<String, Object?> map) => MonthlySaving(
    id: (map['id'] as num?)?.toInt(),
    month: DateTime.parse(map['month_start'] as String),
    amount: (map['amount'] as num).toDouble(),
    note: map['note'] as String? ?? '',
  );
}
