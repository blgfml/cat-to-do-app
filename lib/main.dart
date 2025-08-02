import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'constants/app_theme.dart';
import 'viewmodels/task_viewmodel.dart';
import 'views/home_screen.dart';

void main() {
  runApp(const CatTodoApp());
}

class CatTodoApp extends StatelessWidget {
  const CatTodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => TaskViewModel()..initialize(),
        ),
      ],
      child: MaterialApp(
        title: 'Purrfect Tasks 🐱',
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
