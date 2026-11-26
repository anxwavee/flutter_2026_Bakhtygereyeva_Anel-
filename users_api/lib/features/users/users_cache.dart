import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'user.dart';

class UsersCache {
  const UsersCache();

  static const _fileName = 'users.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<void> save(List<User> users) async {
    final f = await _file();
    await f.writeAsString(
      jsonEncode([for (final u in users) u.toJson()]),
      flush: true,
    );
  }

  Future<List<User>?> load() async {
    final f = await _file();
    if (!await f.exists()) return null;
    try {
      final data = jsonDecode(await f.readAsString()) as List;
      return [for (final e in data) User.fromJson(e as Map<String, dynamic>)];
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
