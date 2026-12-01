import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  PackageInfo? _info;

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _info = info;
    });
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;

    String mode = 'debug';
    if (kReleaseMode) {
      mode = 'release';
    } else if (kProfileMode) {
      mode = 'profile';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(
              info == null
                  ? 'Version ...'
                  : 'Version ${info.version} (${info.buildNumber})',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.build),
            title: const Text('Build mode'),
            subtitle: Text(mode),
          ),
          const ListTile(
            leading: Icon(Icons.layers),
            title: Text('Environment'),
            subtitle: Text(Env.name),
          ),
          const ListTile(
            leading: Icon(Icons.dns),
            title: Text('API host'),
            subtitle: Text(Env.host),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Licences'),
            onTap: () {
              showLicensePage(
                context: context,
                applicationName: 'Users',
                applicationVersion: info?.version,
              );
            },
          ),
        ],
      ),
    );
  }
}
