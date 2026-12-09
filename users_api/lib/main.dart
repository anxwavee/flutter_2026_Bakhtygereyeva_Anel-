import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/pref_keys.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(PrefKeys.darkMode) ?? false;
  final city = await prefs.getString(PrefKeys.cityFilter);
  final email = await prefs.getString(PrefKeys.email);
  final avatar = await _ifExists(await prefs.getString(PrefKeys.avatarPath));

  const store = SecureStore();
  if (!(await prefs.getBool(PrefKeys.installed) ?? false)) {
    await store.clear();
    await prefs.setBool(PrefKeys.installed, true);
  }
  final signedIn = await store.readToken() != null;

  final devHost = kDebugMode ? await prefs.getString(PrefKeys.devHost) : null;

  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(
          ApiClient(store, host: devHost ?? Env.host),
          const UsersCache(),
        );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              SettingsModel(prefs, dark: dark, city: city, avatarPath: avatar),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              AuthModel(store, prefs, signedIn: signedIn, email: email),
        ),
        ChangeNotifierProvider(create: (_) => UsersModel(repo)..load()),
      ],
      child: const App(),
    ),
  );
}

Future<String?> _ifExists(String? path) async {
  if (path == null) return null;
  return await File(path).exists() ? path : null;
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;

    return MaterialApp(
      title: 'Users',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
