import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/pref_keys.dart';
import '../../core/storage/secure_store.dart';

class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();
}

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, this._prefs, {required this._signedIn, this._email});

  final SecureStore _store;
  final SharedPreferencesAsync _prefs;

  bool _signedIn;
  String? _email;
  bool busy = false;

  bool get signedIn => _signedIn;
  String? get email => _email;

  Future<void> login(String email, String password) async {
    busy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (password.length < 8) throw const InvalidCredentialsException();
      await _store.saveToken('tok_${email.hashCode}');
      await _prefs.setString(PrefKeys.email, email);
      _email = email;
      _signedIn = true;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _store.clear();
    await _prefs.remove(PrefKeys.email);
    _signedIn = false;
    _email = null;
    notifyListeners();
  }

  Future<String?> debugToken() => _store.readToken();
}
