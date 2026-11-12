import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'debug_checks.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

// flutter run --dart-define=CHECKS=true  -> runs the Level 2 and 3 checks
const runChecks = bool.fromEnvironment('CHECKS');

Future<void> main() async {
  final repo = UserRepository(ApiClient(http.Client()));

  if (runChecks) {
    checkModel();
    await checkRepository(repo);
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => UsersModel(repo)..load(),
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Users API',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const UsersScreen(),
    );
  }
}
