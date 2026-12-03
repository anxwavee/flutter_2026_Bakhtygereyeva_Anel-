import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/user_json.dart';

HttpUserRepository repoWith(MockClient client) => HttpUserRepository(
  ApiClient(FakeSecureStore(), client: client),
  const UsersCache(),
);

void main() {
  test('404 → NotFoundException', () {
    final repo = repoWith(
      MockClient((_) async => http.Response('{"error":"gone"}', 404)),
    );
    expect(repo.getById(99), throwsA(isA<NotFoundException>()));
  });

  test('500 → ServerException', () {
    final repo = repoWith(MockClient((_) async => http.Response('oops', 500)));
    expect(repo.getById(1), throwsA(isA<ServerException>()));
  });

  test('SocketException → NoConnectionException', () {
    final repo = repoWith(
      MockClient((_) => throw const SocketException('down')),
    );
    expect(repo.getById(1), throwsA(isA<NoConnectionException>()));
  });

  // Level 5: the server breaks the contract → the repository maps it.
  test('lat as a number → BadResponseException', () {
    final bad = jsonDecode(user1Json) as Map<String, dynamic>;
    (bad['address'] as Map<String, dynamic>)['geo'] = {
      'lat': -37.3159,
      'lng': '81.1496',
    };
    final repo = repoWith(
      MockClient((_) async => http.Response(jsonEncode(bad), 200)),
    );
    expect(repo.getById(1), throwsA(isA<BadResponseException>()));
  });
}
