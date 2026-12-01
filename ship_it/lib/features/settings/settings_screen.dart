import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../about/about_screen.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickHost(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final hosts = [Env.host, '10.0.2.2:8080', 'example.invalid'];

    final picked = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('API host'),
          children: [
            for (final h in hosts)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, h),
                child: Text(h),
              ),
          ],
        );
      },
    );
    if (picked == null) return;

    // picking the built-in host removes the override
    if (picked == Env.host) {
      await settings.setDevHost(null);
    } else {
      await settings.setDevHost(picked);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Restart the app to use this host')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities = List<String>.of(context.watch<UsersModel>().cities);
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
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(settings.devHost ?? Env.host),
              onTap: () => _pickHost(context),
            ),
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
