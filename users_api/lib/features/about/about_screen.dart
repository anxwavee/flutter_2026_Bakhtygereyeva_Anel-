import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snap) {
          final info = snap.data;
          if (info == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final version = '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.tag),
                title: const Text('Version'),
                subtitle: Text(version),
              ),
              const ListTile(
                leading: Icon(Icons.build),
                title: Text('Build mode'),
                subtitle: Text(_mode),
              ),
              const ListTile(
                leading: Icon(Icons.layers),
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              const ListTile(
                leading: Icon(Icons.public),
                title: Text('API host'),
                subtitle: Text(Env.host),
              ),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Open-source licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
