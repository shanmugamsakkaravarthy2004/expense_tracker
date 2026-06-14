class SavingsGoal {
  const SavingsGoal({
    this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
  });

  final int? id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;

  double get progress =>
      targetAmount == 0 ? 0 : (currentAmount / targetAmount).clamp(0, 1);
  double get remaining => (targetAmount - currentAmount).clamp(0, targetAmount);

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'target_amount': targetAmount,
    'current_amount': currentAmount,
    'target_date': targetDate.toIso8601String(),
  };

  factory SavingsGoal.fromMap(Map<String, Object?> map) => SavingsGoal(
    id: map['id'] as int?,
    name: map['name'] as String,
    targetAmount: (map['target_amount'] as num).toDouble(),
    currentAmount: (map['current_amount'] as num).toDouble(),
    targetDate: DateTime.parse(map['target_date'] as String),
  );
}
