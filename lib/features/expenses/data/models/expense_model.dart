import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/new_expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.title,
    required super.amountKobo,
    required super.category,
    required super.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      amountKobo: json['amountKobo'] as int,
      category: ExpenseCategory.fromWire(json['category'] as String?),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  static Map<String, dynamic> creationBody(NewExpense expense) {
    return {
      'title': expense.title,
      'amountKobo': expense.amountKobo,
      'category': expense.category?.wireName,
    };
  }
}
