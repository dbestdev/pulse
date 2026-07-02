part of 'expense_list_bloc.dart';

sealed class ExpenseListEvent extends Equatable {
  const ExpenseListEvent();

  @override
  List<Object?> get props => [];
}

class ExpensesRequested extends ExpenseListEvent {
  const ExpensesRequested();
}

class ExpensesRefreshed extends ExpenseListEvent {
  const ExpensesRefreshed();
}

class ExpenseAdded extends ExpenseListEvent {
  const ExpenseAdded(this.expense);

  final Expense expense;

  @override
  List<Object?> get props => [expense];
}

class ExpenseRemoved extends ExpenseListEvent {
  const ExpenseRemoved(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
