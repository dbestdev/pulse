import '../../../../core/usecases/usecase.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetExpenses implements UseCase<List<Expense>, NoParams> {
  GetExpenses(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<List<Expense>> call(NoParams params) => _repository.getExpenses();
}
