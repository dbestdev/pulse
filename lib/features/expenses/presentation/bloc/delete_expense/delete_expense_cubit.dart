import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/error/failures.dart';
import '../../../domain/usecases/delete_expense.dart';

part 'delete_expense_state.dart';

class DeleteExpenseCubit extends Cubit<DeleteExpenseState> {
  DeleteExpenseCubit({required DeleteExpense deleteExpense})
      : _deleteExpense = deleteExpense,
        super(const DeleteExpenseState());

  final DeleteExpense _deleteExpense;

  Future<void> delete(String id) async {
    emit(const DeleteExpenseState(status: DeleteExpenseStatus.deleting));
    try {
      await _deleteExpense(id);
      emit(const DeleteExpenseState(status: DeleteExpenseStatus.success));
    } on Failure catch (failure) {
      emit(
        DeleteExpenseState(
          status: DeleteExpenseStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
