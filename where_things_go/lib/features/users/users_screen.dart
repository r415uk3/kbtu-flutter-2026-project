import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/users_body.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => _open(context, const ProfileScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _open(context, const SettingsScreen()),
          ),
        ],
      ),
      body: UsersBody(
        loading: model.loading,
        error: model.error,
        fromCache: model.fromCache,
        users: model.usersIn(settings.city),
        cities: model.cities,
        city: settings.city,
        onRetry: model.load,
        onCity: settings.setCity,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _open(context, const NewUserScreen()),
        child: const Icon(Icons.add),
      ),
    );
  }
}
