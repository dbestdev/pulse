import 'package:equatable/equatable.dart';

import 'expense_category.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.title,
    required this.amountKobo,
    required this.category,
    required this.createdAt,
  });

  final String id;
  final String title;
  final int amountKobo;
  final ExpenseCategory? category;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, title, amountKobo, category, createdAt];
}
