class Expense {
  final int? id;
  final double amount;
  final int categoryId;
  final String description;
  final DateTime date;

  Expense({
    this.id,
    required this.amount,
    required this.categoryId,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category_id': categoryId,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      amount: map['amount'],
      categoryId: map['category_id'],
      description: map['description'],
      date: DateTime.parse(map['date']),
    );
  }

  Expense copyWith({
    int? id,
    double? amount,
    int? categoryId,
    String? description,
    DateTime? date,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      date: date ?? this.date,
    );
  }
}
