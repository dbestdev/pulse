import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../injection_container.dart';
import '../../domain/entities/expense.dart';
import '../bloc/expense_list/expense_list_bloc.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/expense_tile.dart';
import '../widgets/total_header.dart';
import 'add_expense_page.dart';
import 'expense_detail_page.dart';

class ExpenseListPage extends StatelessWidget {
  const ExpenseListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ExpenseListBloc>()..add(const ExpensesRequested()),
      child: const ExpenseListView(),
    );
  }
}

class ExpenseListView extends StatelessWidget {
  const ExpenseListView({super.key});

  Future<void> _refresh(BuildContext context) {
    final bloc = context.read<ExpenseListBloc>();
    bloc.add(const ExpensesRefreshed());
    return bloc.stream.firstWhere(
      (state) => state.status != ExpenseListStatus.loading,
    );
  }

  Future<void> _openAdd(BuildContext context) async {
    final created = await Navigator.of(context).push<Expense>(
      MaterialPageRoute(builder: (_) => const AddExpensePage()),
    );
    if (created != null && context.mounted) {
      context.read<ExpenseListBloc>().add(ExpenseAdded(created));
      _showSnack(context, 'Expense added');
    }
  }

  Future<void> _openDetail(BuildContext context, Expense expense) async {
    final deletedId = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ExpenseDetailPage(expense: expense)),
    );
    if (deletedId != null && context.mounted) {
      context.read<ExpenseListBloc>().add(ExpenseRemoved(deletedId));
      _showSnack(context, 'Expense deleted');
    }
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pulse')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAdd(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: BlocConsumer<ExpenseListBloc, ExpenseListState>(
        listenWhen: (previous, current) =>
            current.status == ExpenseListStatus.failure &&
            current.expenses.isNotEmpty,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Could not refresh'),
                action: SnackBarAction(
                  label: 'Retry',
                  onPressed: () =>
                      context.read<ExpenseListBloc>().add(const ExpensesRefreshed()),
                ),
              ),
            );
        },
        builder: (context, state) {
          if (state.status == ExpenseListStatus.loading &&
              state.expenses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ExpenseListStatus.failure &&
              state.expenses.isEmpty) {
            return ErrorView(
              message: state.errorMessage ?? 'Please try again.',
              onRetry: () =>
                  context.read<ExpenseListBloc>().add(const ExpensesRequested()),
            );
          }

          return RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: TotalHeader(
                      totalKobo: state.totalKobo,
                      count: state.expenses.length,
                    ),
                  ),
                ),
                if (state.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyView(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    sliver: SliverList.builder(
                      itemCount: state.expenses.length,
                      itemBuilder: (context, index) {
                        final expense = state.expenses[index];
                        return ExpenseTile(
                          expense: expense,
                          onTap: () => _openDetail(context, expense),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
