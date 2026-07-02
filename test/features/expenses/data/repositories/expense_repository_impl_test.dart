import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pulse/core/error/exceptions.dart';
import 'package:pulse/core/error/failures.dart';
import 'package:pulse/features/expenses/data/datasources/expense_remote_data_source.dart';
import 'package:pulse/features/expenses/data/models/expense_model.dart';
import 'package:pulse/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:pulse/features/expenses/domain/entities/expense_category.dart';
import 'package:pulse/features/expenses/domain/entities/new_expense.dart';

class _MockRemoteDataSource extends Mock implements ExpenseRemoteDataSource {}

void main() {
  late _MockRemoteDataSource remote;
  late ExpenseRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const NewExpense(
        title: 'fallback',
        amountKobo: 0,
        category: ExpenseCategory.other,
      ),
    );
  });

  setUp(() {
    remote = _MockRemoteDataSource();
    repository = ExpenseRepositoryImpl(remote);
  });

  final sample = ExpenseModel(
    id: 'exp_1',
    title: 'Lunch',
    amountKobo: 250000,
    category: ExpenseCategory.food,
    createdAt: DateTime.utc(2026, 6, 20),
  );

  group('getExpenses', () {
    test('returns the list from the data source', () async {
      when(() => remote.getExpenses()).thenAnswer((_) async => [sample]);

      final result = await repository.getExpenses();

      expect(result, [sample]);
      verify(() => remote.getExpenses()).called(1);
    });

    test('maps ServerException to ServerFailure', () {
      when(() => remote.getExpenses())
          .thenThrow(ServerException('internal error'));

      expect(
        () => repository.getExpenses(),
        throwsA(isA<ServerFailure>()
            .having((f) => f.message, 'message', 'internal error')),
      );
    });

    test('maps NetworkException to NetworkFailure', () {
      when(() => remote.getExpenses())
          .thenThrow(NetworkException('offline'));

      expect(
        () => repository.getExpenses(),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('addExpense', () {
    const newExpense = NewExpense(
      title: 'Lunch',
      amountKobo: 250000,
      category: ExpenseCategory.food,
    );

    test('maps ValidationException to ValidationFailure', () {
      when(() => remote.addExpense(any()))
          .thenThrow(ValidationException('title is required'));

      expect(
        () => repository.addExpense(newExpense),
        throwsA(isA<ValidationFailure>()
            .having((f) => f.message, 'message', 'title is required')),
      );
    });
  });

  group('deleteExpense', () {
    test('maps NotFoundException to NotFoundFailure', () {
      when(() => remote.deleteExpense(any()))
          .thenThrow(NotFoundException('expense not found'));

      expect(
        () => repository.deleteExpense('exp_1'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
