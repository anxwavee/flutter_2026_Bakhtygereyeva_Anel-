import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fakes/user_json.dart';

void main() {
  test('fromJson parses user 1', () {
    final u = User.fromJson(jsonDecode(user1Json) as Map<String, dynamic>);
    expect(u.name, 'Leanne Graham');
    expect(u.address.city, 'Gwenborough');
    expect(u.address.geo.lat, -37.3159);
  });

  test('fromJson with a string id throws TypeError', () {
    final json = jsonDecode(user1Json) as Map<String, dynamic>;
    json['id'] = '1';
    expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
  });

  // Level 5: the planted bug, reproduced.
  test('Geo.fromJson with lat as a number throws TypeError', () {
    final json = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};
    expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
  });
}
