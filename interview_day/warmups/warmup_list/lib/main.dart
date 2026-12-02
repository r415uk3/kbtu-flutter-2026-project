import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_model.dart';
import 'tasks_repository.dart';
import 'tasks_screen.dart';

void main() {
  final repository = FakeTasksRepository();

  runApp(
    ChangeNotifierProvider(
      create: (context) => TasksModel(repository)..load(),
      child: MyApp(repository: repository),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repository});

  final FakeTasksRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warm-up 2',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: TasksScreen(repository: repository),
    );
  }
}
