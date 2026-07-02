import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/expense.dart';
import '../bloc/delete_expense/delete_expense_cubit.dart';
import '../utils/category_display.dart';
import '../widgets/category_badge.dart';

class ExpenseDetailPage extends StatelessWidget {
  const ExpenseDetailPage({super.key, required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DeleteExpenseCubit>(),
      child: _ExpenseDetailView(expense: expense),
    );
  }
}

class _ExpenseDetailView extends StatelessWidget {
  const _ExpenseDetailView({required this.expense});

  final Expense expense;

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          'This will permanently remove "${expense.title}".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<DeleteExpenseCubit>().delete(expense.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Expense')),
      body: BlocConsumer<DeleteExpenseCubit, DeleteExpenseState>(
        listener: (context, state) {
          if (state.status == DeleteExpenseStatus.success) {
            Navigator.of(context).pop(expense.id);
          } else if (state.status == DeleteExpenseStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? 'Could not delete'),
                ),
              );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(expense.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  Text(
                    CurrencyFormatter.formatKobo(expense.amountKobo),
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CategoryBadge(category: expense.category),
                  const SizedBox(height: 24),
                  _DetailRow(
                    label: 'Category',
                    value: expense.category.label,
                  ),
                  _DetailRow(
                    label: 'Date',
                    value: DateFormatter.full(expense.createdAt),
                  ),
                  _DetailRow(label: 'Reference', value: expense.id),
                  const Spacer(),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(color: theme.colorScheme.error),
                    ),
                    onPressed: state.isDeleting
                        ? null
                        : () => _confirmAndDelete(context),
                    icon: state.isDeleting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_outline),
                    label: const Text('Delete expense'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
