import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/expenses/presentation/pages/expense_list_page.dart';

class PulseApp extends StatelessWidget {
  const PulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const ExpenseListPage(),
    );
  }
}
