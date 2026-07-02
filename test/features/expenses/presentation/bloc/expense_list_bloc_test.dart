import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pulse/core/error/failures.dart';
import 'package:pulse/core/usecases/usecase.dart';
import 'package:pulse/features/expenses/domain/entities/expense.dart';
import 'package:pulse/features/expenses/domain/entities/expense_category.dart';
import 'package:pulse/features/expenses/domain/usecases/get_expenses.dart';
import 'package:pulse/features/expenses/presentation/bloc/expense_list/expense_list_bloc.dart';

class _MockGetExpenses extends Mock implements GetExpenses {}

Expense _expense(String id, DateTime createdAt) => Expense(
      id: id,
      title: id,
      amountKobo: 1000,
      category: ExpenseCategory.food,
      createdAt: createdAt,
    );

void main() {
  late _MockGetExpenses getExpenses;

  final older = _expense('older', DateTime.utc(2026, 1, 1));
  final newer = _expense('newer', DateTime.utc(2026, 2, 1));

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() => getExpenses = _MockGetExpenses());

  ExpenseListBloc build() => ExpenseListBloc(getExpenses: getExpenses);

  group('ExpensesRequested', () {
    blocTest<ExpenseListBloc, ExpenseListState>(
      'emits loading then success with newest expense first',
      setUp: () => when(() => getExpenses(any()))
          .thenAnswer((_) async => [older, newer]),
      build: build,
      act: (bloc) => bloc.add(const ExpensesRequested()),
      expect: () => [
        const ExpenseListState(status: ExpenseListStatus.loading),
        ExpenseListState(
          status: ExpenseListStatus.success,
          expenses: [newer, older],
        ),
      ],
    );

    blocTest<ExpenseListBloc, ExpenseListState>(
      'emits loading then failure with the message',
      setUp: () => when(() => getExpenses(any()))
          .thenThrow(const ServerFailure('internal error')),
      build: build,
      act: (bloc) => bloc.add(const ExpensesRequested()),
      expect: () => [
        const ExpenseListState(status: ExpenseListStatus.loading),
        const ExpenseListState(
          status: ExpenseListStatus.failure,
          errorMessage: 'internal error',
        ),
      ],
    );
  });

  group('ExpensesRefreshed', () {
    blocTest<ExpenseListBloc, ExpenseListState>(
      'emits loading then success even when the data is unchanged',
      setUp: () =>
          when(() => getExpenses(any())).thenAnswer((_) async => [older]),
      build: build,
      seed: () => ExpenseListState(
        status: ExpenseListStatus.success,
        expenses: [older],
      ),
      act: (bloc) => bloc.add(const ExpensesRefreshed()),
      expect: () => [
        ExpenseListState(
          status: ExpenseListStatus.loading,
          expenses: [older],
        ),
        ExpenseListState(
          status: ExpenseListStatus.success,
          expenses: [older],
        ),
      ],
    );
  });

  group('mutations', () {
    blocTest<ExpenseListBloc, ExpenseListState>(
      'ExpenseAdded prepends and keeps the list sorted',
      build: build,
      seed: () => ExpenseListState(
        status: ExpenseListStatus.success,
        expenses: [older],
      ),
      act: (bloc) => bloc.add(ExpenseAdded(newer)),
      expect: () => [
        ExpenseListState(
          status: ExpenseListStatus.success,
          expenses: [newer, older],
        ),
      ],
    );

    blocTest<ExpenseListBloc, ExpenseListState>(
      'ExpenseRemoved drops the matching expense',
      build: build,
      seed: () => ExpenseListState(
        status: ExpenseListStatus.success,
        expenses: [newer, older],
      ),
      act: (bloc) => bloc.add(ExpenseRemoved('newer')),
      expect: () => [
        ExpenseListState(
          status: ExpenseListStatus.success,
          expenses: [older],
        ),
      ],
    );
  });

  test('totalKobo sums every expense', () {
    final state = ExpenseListState(
      status: ExpenseListStatus.success,
      expenses: [older, newer],
    );

    expect(state.totalKobo, 2000);
  });
}
