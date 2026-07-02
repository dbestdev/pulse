import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/new_expense.dart';
import '../models/expense_model.dart';

abstract class ExpenseRemoteDataSource {
  Future<List<ExpenseModel>> getExpenses();

  Future<ExpenseModel> addExpense(NewExpense expense);

  Future<void> deleteExpense(String id);
}

class ExpenseRemoteDataSourceImpl implements ExpenseRemoteDataSource {
  ExpenseRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ExpenseModel>> getExpenses() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.expensesPath,
      );
      final data = response.data?['expenses'] as List<dynamic>? ?? [];
      return data
          .map((item) => ExpenseModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<ExpenseModel> addExpense(NewExpense expense) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.expensesPath,
        data: ExpenseModel.creationBody(expense),
      );
      return ExpenseModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    try {
      await _dio.delete<void>(ApiConstants.expensePath(id));
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Exception _mapError(DioException error) {
    final response = error.response;
    if (response == null) {
      return NetworkException('Could not reach the server. Check your connection.');
    }

    final message = _messageFromBody(response.data);
    switch (response.statusCode) {
      case 400:
        return ValidationException(message ?? 'The request was invalid.');
      case 404:
        return NotFoundException(message ?? 'The expense was not found.');
      default:
        return ServerException(message ?? 'Something went wrong. Please try again.');
    }
  }

  String? _messageFromBody(dynamic body) {
    if (body is Map<String, dynamic>) {
      final error = body['error'];
      if (error is String && error.isNotEmpty) return error;
    }
    return null;
  }
}
