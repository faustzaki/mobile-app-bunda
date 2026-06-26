import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/database/isar_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Isar DB
  final isarService = IsarService();
  await isarService.db;

  runApp(const BundaApp());
}

class BundaApp extends StatelessWidget {
  const BundaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bunda+',
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: Center(
          child: Text('Bunda+ Init Successful!'),
        ),
      ),
    );
  }
}
