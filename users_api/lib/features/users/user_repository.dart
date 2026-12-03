import 'dart:convert';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  const HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.https(_api.host, path, query);

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final data = await _api.get(_uri('/users'));
    return _parse('users', () {
      return (data as List)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<User> getById(int id) async {
    final data = await _api.get(_uri('/users/$id'));
    return _parse(
      'users/$id',
      () => User.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<User> create(User draft) async {
    final body = draft.toJson()..remove('id');
    final data = await _api.post(_uri('/users'), jsonEncode(body));
    return _parse(
      'POST users',
      () => User.fromJson(data as Map<String, dynamic>),
    );
  }

  T _parse<T>(String where, T Function() parse) {
    try {
      return parse();
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$where: $e');
    }
  }
}
