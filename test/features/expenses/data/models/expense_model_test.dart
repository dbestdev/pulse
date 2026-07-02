import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/features/expenses/data/models/expense_model.dart';
import 'package:pulse/features/expenses/domain/entities/expense_category.dart';
import 'package:pulse/features/expenses/domain/entities/new_expense.dart';

void main() {
  group('ExpenseModel.fromJson', () {
    test('parses a full expense', () {
      final model = ExpenseModel.fromJson(const {
        'id': 'exp_a1b2c3d4',
        'title': 'Bolt to office',
        'amountKobo': 320000,
        'category': 'Transport',
        'createdAt': '2026-06-20T08:14:00Z',
      });

      expect(model.id, 'exp_a1b2c3d4');
      expect(model.title, 'Bolt to office');
      expect(model.amountKobo, 320000);
      expect(model.category, ExpenseCategory.transport);
      expect(model.createdAt, DateTime.utc(2026, 6, 20, 8, 14));
    });

    test('parses a null category', () {
      final model = ExpenseModel.fromJson(const {
        'id': 'exp_1',
        'title': 'Airtime',
        'amountKobo': 50000,
        'category': null,
        'createdAt': '2026-06-20T08:14:00Z',
      });

      expect(model.category, isNull);
    });

    test('throws on an unknown category', () {
      expect(
        () => ExpenseModel.fromJson(const {
          'id': 'exp_1',
          'title': 'Mystery',
          'amountKobo': 100,
          'category': 'Groceries',
          'createdAt': '2026-06-20T08:14:00Z',
        }),
        throwsArgumentError,
      );
    });
  });

  group('ExpenseModel.creationBody', () {
    test('serialises category to its wire name', () {
      final body = ExpenseModel.creationBody(
        const NewExpense(
          title: 'Lunch',
          amountKobo: 250000,
          category: ExpenseCategory.food,
        ),
      );

      expect(body, {
        'title': 'Lunch',
        'amountKobo': 250000,
        'category': 'Food',
      });
    });

    test('sends null when no category is chosen', () {
      final body = ExpenseModel.creationBody(
        const NewExpense(title: 'Lunch', amountKobo: 250000, category: null),
      );

      expect(body['category'], isNull);
    });
  });
}
