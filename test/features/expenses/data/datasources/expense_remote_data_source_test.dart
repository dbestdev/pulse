import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pulse/core/error/exceptions.dart';
import 'package:pulse/features/expenses/data/datasources/expense_remote_data_source.dart';
import 'package:pulse/features/expenses/domain/entities/expense_category.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late _MockDio dio;
  late ExpenseRemoteDataSourceImpl dataSource;

  setUp(() {
    dio = _MockDio();
    dataSource = ExpenseRemoteDataSourceImpl(dio);
  });

  final options = RequestOptions(path: '/expenses');

  DioException dioError(int statusCode, Object body) {
    return DioException(
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: statusCode,
        data: body,
      ),
    );
  }

  group('getExpenses', () {
    test('parses the wrapped expenses list', () async {
      when(() => dio.get<Map<String, dynamic>>(any())).thenAnswer(
        (_) async => Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'expenses': [
              {
                'id': 'exp_1',
                'title': 'Lunch',
                'amountKobo': 250000,
                'category': 'Food',
                'createdAt': '2026-06-20T08:14:00Z',
              },
            ],
          },
        ),
      );

      final result = await dataSource.getExpenses();

      expect(result, hasLength(1));
      expect(result.first.title, 'Lunch');
      expect(result.first.category, ExpenseCategory.food);
    });

    test('throws ServerException on a 500 with the server message', () {
      when(() => dio.get<Map<String, dynamic>>(any()))
          .thenThrow(dioError(500, {'error': 'internal error'}));

      expect(
        () => dataSource.getExpenses(),
        throwsA(isA<ServerException>()
            .having((e) => e.message, 'message', 'internal error')),
      );
    });

    test('throws NetworkException when there is no response', () {
      when(() => dio.get<Map<String, dynamic>>(any())).thenThrow(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        () => dataSource.getExpenses(),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('deleteExpense', () {
    test('throws NotFoundException on a 404', () {
      when(() => dio.delete<void>(any()))
          .thenThrow(dioError(404, {'error': 'expense not found'}));

      expect(
        () => dataSource.deleteExpense('missing'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
