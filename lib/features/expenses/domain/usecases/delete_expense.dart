import '../../../../core/usecases/usecase.dart';
import '../repositories/expense_repository.dart';

class DeleteExpense implements UseCase<void, String> {
  DeleteExpense(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<void> call(String id) => _repository.deleteExpense(id);
}
