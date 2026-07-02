import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'core/network/dio_client.dart';
import 'features/expenses/data/datasources/expense_remote_data_source.dart';
import 'features/expenses/data/repositories/expense_repository_impl.dart';
import 'features/expenses/domain/repositories/expense_repository.dart';
import 'features/expenses/domain/usecases/add_expense.dart';
import 'features/expenses/domain/usecases/delete_expense.dart';
import 'features/expenses/domain/usecases/get_expenses.dart';
import 'features/expenses/presentation/bloc/add_expense/add_expense_cubit.dart';
import 'features/expenses/presentation/bloc/delete_expense/delete_expense_cubit.dart';
import 'features/expenses/presentation/bloc/expense_list/expense_list_bloc.dart';

final GetIt sl = GetIt.instance;

void configureDependencies() {
  sl.registerLazySingleton<Dio>(createDio);

  sl.registerLazySingleton<ExpenseRemoteDataSource>(
    () => ExpenseRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetExpenses(sl()));
  sl.registerLazySingleton(() => AddExpense(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));

  sl.registerFactory(() => ExpenseListBloc(getExpenses: sl()));
  sl.registerFactory(() => AddExpenseCubit(addExpense: sl()));
  sl.registerFactory(() => DeleteExpenseCubit(deleteExpense: sl()));
}
