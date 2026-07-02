import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/new_expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_remote_data_source.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._remoteDataSource);

  final ExpenseRemoteDataSource _remoteDataSource;

  @override
  Future<List<Expense>> getExpenses() {
    return _guard(() => _remoteDataSource.getExpenses());
  }

  @override
  Future<Expense> addExpense(NewExpense expense) {
    return _guard(() => _remoteDataSource.addExpense(expense));
  }

  @override
  Future<void> deleteExpense(String id) {
    return _guard(() => _remoteDataSource.deleteExpense(id));
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ValidationException catch (error) {
      throw ValidationFailure(error.message);
    } on NotFoundException catch (error) {
      throw NotFoundFailure(error.message);
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    } on NetworkException catch (error) {
      throw NetworkFailure(error.message);
    }
  }
}
