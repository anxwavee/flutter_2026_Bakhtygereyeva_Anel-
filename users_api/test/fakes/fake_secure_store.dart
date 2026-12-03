import 'package:users_api/core/storage/secure_store.dart';

/// In-memory SecureStore: the real one calls a platform plugin,
/// which does not exist in unit tests.
class FakeSecureStore implements SecureStore {
  FakeSecureStore([this.token]);

  String? token;

  @override
  Future<void> saveToken(String t) async => token = t;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}
