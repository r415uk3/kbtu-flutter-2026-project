import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:survive_restart/debug_checks.dart';
import 'package:survive_restart/features/users/user.dart';

void main() {
  test('fromJson reads user 1', () {
    final user = User.fromJson(jsonDecode(user1Json) as Map<String, dynamic>);
    expect(user.id, 1);
    expect(user.address.city, 'Gwenborough');
    expect(user.address.geo.lat, -37.3159);
    expect(user.company.name, 'Romaguera-Crona');
    expect(user.phoneDigits, '1770736803156442');
  });

  test('toJson -> fromJson gives the same user', () {
    final user = User.fromJson(jsonDecode(user1Json) as Map<String, dynamic>);
    final again = User.fromJson(user.toJson());
    expect(again, user);
    expect(again.toJson(), user.toJson());
  });
}
