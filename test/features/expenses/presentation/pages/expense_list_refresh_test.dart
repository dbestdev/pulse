import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pulse/core/usecases/usecase.dart';
import 'package:pulse/features/expenses/domain/entities/expense.dart';
import 'package:pulse/features/expenses/domain/entities/expense_category.dart';
import 'package:pulse/features/expenses/domain/usecases/get_expenses.dart';
import 'package:pulse/features/expenses/presentation/bloc/expense_list/expense_list_bloc.dart';
import 'package:pulse/features/expenses/presentation/pages/expense_list_page.dart';
import 'package:pulse/injection_container.dart';

class _MockGetExpenses extends Mock implements GetExpenses {}

void main() {
  late _MockGetExpenses getExpenses;

  final expense = Expense(
    id: 'exp_1',
    title: 'Groceries',
    amountKobo: 1255050,
    category: ExpenseCategory.food,
    createdAt: DateTime.utc(2026, 6, 21),
  );

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getExpenses = _MockGetExpenses();
    when(() => getExpenses(any())).thenAnswer((_) async => [expense]);
    sl.registerLazySingleton<GetExpenses>(() => getExpenses);
    sl.registerFactory(() => ExpenseListBloc(getExpenses: sl()));
  });

  tearDown(() => sl.reset());

  testWidgets('pull to refresh finishes and hides the spinner', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseListPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(find.text('Groceries'), findsOneWidget);

    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.byType(RefreshProgressIndicator), findsNothing);
    verify(() => getExpenses(any())).called(2);
  });
}
