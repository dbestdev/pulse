import '../../../../core/usecases/usecase.dart';
import '../entities/expense.dart';
import '../entities/new_expense.dart';
import '../repositories/expense_repository.dart';

class AddExpense implements UseCase<Expense, NewExpense> {
  AddExpense(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<Expense> call(NewExpense params) => _repository.addExpense(params);
}
