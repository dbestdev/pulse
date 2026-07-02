enum ExpenseCategory {
  food('Food'),
  transport('Transport'),
  bills('Bills'),
  other('Other');

  const ExpenseCategory(this.wireName);

  final String wireName;

  static ExpenseCategory? fromWire(String? value) {
    if (value == null) return null;
    for (final category in ExpenseCategory.values) {
      if (category.wireName == value) return category;
    }
    throw ArgumentError('Unknown expense category: $value');
  }
}
