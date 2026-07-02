import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pulse/core/error/failures.dart';
import 'package:pulse/features/expenses/domain/entities/expense.dart';
import 'package:pulse/features/expenses/domain/entities/expense_category.dart';
import 'package:pulse/features/expenses/domain/entities/new_expense.dart';
import 'package:pulse/features/expenses/domain/usecases/add_expense.dart';
import 'package:pulse/features/expenses/presentation/bloc/add_expense/add_expense_cubit.dart';

class _MockAddExpense extends Mock implements AddExpense {}

void main() {
  late _MockAddExpense addExpense;

  const input = NewExpense(
    title: 'Lunch',
    amountKobo: 250000,
    category: ExpenseCategory.food,
  );

  final created = Expense(
    id: 'exp_1',
    title: 'Lunch',
    amountKobo: 250000,
    category: ExpenseCategory.food,
    createdAt: DateTime.utc(2026, 6, 30),
  );

  setUpAll(() => registerFallbackValue(input));

  setUp(() => addExpense = _MockAddExpense());

  blocTest<AddExpenseCubit, AddExpenseState>(
    'emits submitting then success with the created expense',
    setUp: () => when(() => addExpense(any())).thenAnswer((_) async => created),
    build: () => AddExpenseCubit(addExpense: addExpense),
    act: (cubit) => cubit.submit(input),
    expect: () => [
      const AddExpenseState(status: AddExpenseStatus.submitting),
      AddExpenseState(
        status: AddExpenseStatus.success,
        createdExpense: created,
      ),
    ],
  );

  blocTest<AddExpenseCubit, AddExpenseState>(
    'emits submitting then failure with the validation message',
    setUp: () => when(() => addExpense(any()))
        .thenThrow(const ValidationFailure('title is required')),
    build: () => AddExpenseCubit(addExpense: addExpense),
    act: (cubit) => cubit.submit(input),
    expect: () => [
      const AddExpenseState(status: AddExpenseStatus.submitting),
      const AddExpenseState(
        status: AddExpenseStatus.failure,
        errorMessage: 'title is required',
      ),
    ],
  );
}
