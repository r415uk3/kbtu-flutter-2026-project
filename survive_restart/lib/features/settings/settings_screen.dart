import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>().items;

    final cities = <String>[];
    for (final u in users) {
      if (!cities.contains(u.address.city)) {
        cities.add(u.address.city);
      }
    }
    final saved = settings.city;
    if (saved != null && !cities.contains(saved)) {
      cities.add(saved);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (v) => settings.setDark(v),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            initialValue: settings.city,
            decoration: const InputDecoration(labelText: 'City filter'),
            items: [
              const DropdownMenuItem(value: null, child: Text('All cities')),
              for (final c in cities)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (c) => settings.setCity(c),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () {
              Navigator.popUntil(context, (route) => route.isFirst);
              context.read<AuthModel>().logout();
            },
          ),
        ],
      ),
    );
  }
}
