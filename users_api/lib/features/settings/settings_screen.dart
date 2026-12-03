import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../profile/profile_screen.dart';
import '../users/users_model.dart';
import 'settings_model.dart';
import 'widgets/city_filter.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>().items;

    final cities = {
      for (final u in users)
        if (u.address.city.isNotEmpty) u.address.city,
    }.toList()..sort();
    final current = cities.contains(s.city) ? s.city : null;
    final avatar = s.avatarPath;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: CircleAvatar(
              foregroundImage: avatar == null ? null : FileImage(File(avatar)),
              child: const Icon(Icons.person),
            ),
            title: const Text('Profile photo'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Dark mode'),
            value: s.dark,
            onChanged: s.setDark,
          ),
          CityFilter(cities: cities, current: current, onChanged: s.setCity),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async {
              final auth = context.read<AuthModel>();
              Navigator.of(context).popUntil((r) => r.isFirst);
              await auth.logout();
            },
          ),
        ],
      ),
    );
  }
}
