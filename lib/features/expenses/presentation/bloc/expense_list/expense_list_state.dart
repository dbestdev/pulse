part of 'expense_list_bloc.dart';

enum ExpenseListStatus { initial, loading, success, failure }

class ExpenseListState extends Equatable {
  const ExpenseListState({
    this.status = ExpenseListStatus.initial,
    this.expenses = const [],
    this.errorMessage,
  });

  final ExpenseListStatus status;
  final List<Expense> expenses;
  final String? errorMessage;

  bool get isEmpty =>
      status == ExpenseListStatus.success && expenses.isEmpty;

  int get totalKobo =>
      expenses.fold(0, (sum, expense) => sum + expense.amountKobo);

  ExpenseListState copyWith({
    ExpenseListStatus? status,
    List<Expense>? expenses,
    String? errorMessage,
  }) {
    return ExpenseListState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, expenses, errorMessage];
}
