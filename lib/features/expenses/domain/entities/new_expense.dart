import 'package:equatable/equatable.dart';

import 'expense_category.dart';

class NewExpense extends Equatable {
  const NewExpense({
    required this.title,
    required this.amountKobo,
    required this.category,
  });

  final String title;
  final int amountKobo;
  final ExpenseCategory? category;

  @override
  List<Object?> get props => [title, amountKobo, category];
}
