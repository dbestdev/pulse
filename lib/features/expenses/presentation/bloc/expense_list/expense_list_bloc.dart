import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/usecases/get_expenses.dart';

part 'expense_list_event.dart';
part 'expense_list_state.dart';

class ExpenseListBloc extends Bloc<ExpenseListEvent, ExpenseListState> {
  ExpenseListBloc({required GetExpenses getExpenses})
      : _getExpenses = getExpenses,
        super(const ExpenseListState()) {
    on<ExpensesRequested>(_onRequested);
    on<ExpensesRefreshed>(_onRefreshed);
    on<ExpenseAdded>(_onAdded);
    on<ExpenseRemoved>(_onRemoved);
  }

  final GetExpenses _getExpenses;

  Future<void> _onRequested(
    ExpensesRequested event,
    Emitter<ExpenseListState> emit,
  ) async {
    emit(state.copyWith(status: ExpenseListStatus.loading));
    await _load(emit);
  }

  Future<void> _onRefreshed(
    ExpensesRefreshed event,
    Emitter<ExpenseListState> emit,
  ) async {
    emit(state.copyWith(status: ExpenseListStatus.loading));
    await _load(emit);
  }

  Future<void> _load(Emitter<ExpenseListState> emit) async {
    try {
      final expenses = await _getExpenses(const NoParams());
      emit(
        state.copyWith(
          status: ExpenseListStatus.success,
          expenses: _sorted(expenses),
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: ExpenseListStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  void _onAdded(ExpenseAdded event, Emitter<ExpenseListState> emit) {
    emit(
      state.copyWith(
        status: ExpenseListStatus.success,
        expenses: _sorted([event.expense, ...state.expenses]),
      ),
    );
  }

  void _onRemoved(ExpenseRemoved event, Emitter<ExpenseListState> emit) {
    final remaining =
        state.expenses.where((expense) => expense.id != event.id).toList();
    emit(state.copyWith(expenses: remaining));
  }

  List<Expense> _sorted(List<Expense> expenses) {
    final copy = [...expenses];
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }
}
