part of 'add_expense_cubit.dart';

enum AddExpenseStatus { initial, submitting, success, failure }

class AddExpenseState extends Equatable {
  const AddExpenseState({
    this.status = AddExpenseStatus.initial,
    this.createdExpense,
    this.errorMessage,
  });

  final AddExpenseStatus status;
  final Expense? createdExpense;
  final String? errorMessage;

  bool get isSubmitting => status == AddExpenseStatus.submitting;

  @override
  List<Object?> get props => [status, createdExpense, errorMessage];
}
