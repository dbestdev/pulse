import '../entities/expense.dart';
import '../entities/new_expense.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getExpenses();

  Future<Expense> addExpense(NewExpense expense);

  Future<void> deleteExpense(String id);
}
