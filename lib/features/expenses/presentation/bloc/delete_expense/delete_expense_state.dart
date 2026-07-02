part of 'delete_expense_cubit.dart';

enum DeleteExpenseStatus { initial, deleting, success, failure }

class DeleteExpenseState extends Equatable {
  const DeleteExpenseState({
    this.status = DeleteExpenseStatus.initial,
    this.errorMessage,
  });

  final DeleteExpenseStatus status;
  final String? errorMessage;

  bool get isDeleting => status == DeleteExpenseStatus.deleting;

  @override
  List<Object?> get props => [status, errorMessage];
}
