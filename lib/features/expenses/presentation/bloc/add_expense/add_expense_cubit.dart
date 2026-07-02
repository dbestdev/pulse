import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/error/failures.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/new_expense.dart';
import '../../../domain/usecases/add_expense.dart';

part 'add_expense_state.dart';

class AddExpenseCubit extends Cubit<AddExpenseState> {
  AddExpenseCubit({required AddExpense addExpense})
      : _addExpense = addExpense,
        super(const AddExpenseState());

  final AddExpense _addExpense;

  Future<void> submit(NewExpense expense) async {
    emit(const AddExpenseState(status: AddExpenseStatus.submitting));
    try {
      final created = await _addExpense(expense);
      emit(
        AddExpenseState(
          status: AddExpenseStatus.success,
          createdExpense: created,
        ),
      );
    } on Failure catch (failure) {
      emit(
        AddExpenseState(
          status: AddExpenseStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
