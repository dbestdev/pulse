import 'package:flutter/material.dart';

import '../../domain/entities/expense_category.dart';

extension CategoryDisplay on ExpenseCategory? {
  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.bills:
        return 'Bills';
      case ExpenseCategory.other:
        return 'Other';
      case null:
        return 'Uncategorised';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.food:
        return Icons.restaurant_outlined;
      case ExpenseCategory.transport:
        return Icons.directions_bus_outlined;
      case ExpenseCategory.bills:
        return Icons.receipt_long_outlined;
      case ExpenseCategory.other:
        return Icons.category_outlined;
      case null:
        return Icons.help_outline;
    }
  }
}
