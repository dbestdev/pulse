class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://pebblescore-api.dev.pebblescore.com/api';

  static const String bucket = 'wilson';

  static String get expensesPath => '/$bucket/expenses';

  static String expensePath(String id) => '/$bucket/expenses/$id';
}
