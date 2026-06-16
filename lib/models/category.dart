class ExpenseCategory {
  final int? id;
  final String name;
  final String icon;
  final String color;
  final double budget;
  final bool isDefault;

  ExpenseCategory({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.budget = 0,
    this.isDefault = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'budget': budget,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory ExpenseCategory.fromMap(Map<String, dynamic> map) {
    return ExpenseCategory(
      id: map['id'],
      name: map['name'],
      icon: map['icon'],
      color: map['color'],
      budget: map['budget'],
      isDefault: map['is_default'] == 1,
    );
  }

  ExpenseCategory copyWith({
    int? id,
    String? name,
    String? icon,
    String? color,
    double? budget,
    bool? isDefault,
  }) {
    return ExpenseCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      budget: budget ?? this.budget,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  static List<ExpenseCategory> defaultCategories() {
    return [
      ExpenseCategory(name: 'Еда', icon: '🍔', color: '#f87171', budget: 500),
      ExpenseCategory(name: 'Транспорт', icon: '🚗', color: '#60a5fa', budget: 200),
      ExpenseCategory(name: 'Жильё', icon: '🏠', color: '#a78bfa', budget: 800),
      ExpenseCategory(name: 'Покупки', icon: '🛍️', color: '#fb923c', budget: 300),
      ExpenseCategory(name: 'Здоровье', icon: '💊', color: '#34d399', budget: 100),
      ExpenseCategory(name: 'Развлечения', icon: '🎭', color: '#fbbf24', budget: 150),
      ExpenseCategory(name: 'Образование', icon: '📚', color: '#38bdf8', budget: 100),
      ExpenseCategory(name: 'Коммун.', icon: '💡', color: '#818cf8', budget: 200),
      ExpenseCategory(name: 'Путешествия', icon: '✈️', color: '#2dd4bf', budget: 0),
      ExpenseCategory(name: 'Другое', icon: '💰', color: '#94a3b8', budget: 0),
    ];
  }
}
