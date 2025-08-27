import 'package:flutter/material.dart';
import 'package:store_and_sales_system/theme.dart';
import 'package:store_and_sales_system/services/database_helper.dart';
import 'package:store_and_sales_system/services/sample_data.dart';
import 'package:store_and_sales_system/screens/signup_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dbHelper = DatabaseHelper();
  await dbHelper.seedCategories(); // Insère les catégories si elles n’existent pas

  
  try {
    await DatabaseHelper().database;
    debugPrint('Database initialized successfully');
    await SampleDataService().initializeSampleData();
  } catch (e) {
    debugPrint('Error initializing database: $e');
  }
  
  runApp(const StoreAndSalesApp());
}

class StoreAndSalesApp extends StatelessWidget {
  const StoreAndSalesApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Store & Sales Manager ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home:  SignupPage(),
    );
  }
}

