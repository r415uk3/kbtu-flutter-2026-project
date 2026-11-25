import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:where_things_go/core/api/api_client.dart';
import 'package:where_things_go/core/api/api_exception.dart';
import 'package:where_things_go/features/users/user_repository.dart';
import 'package:where_things_go/features/users/users_cache.dart';

HttpUserRepository repoWith(MockClient client) {
  return HttpUserRepository(ApiClient(client: client), UsersCache());
}

const brokenUserJson = '''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {"lat": -37.3159, "lng": "81.1496"}
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {"name": "Romaguera-Crona", "catchPhrase": "Multi-layered"}
}
''';

void main() {
  group('HttpUserRepository', () {
    test('404 → NotFoundException', () async {
      final repo = repoWith(
        MockClient((request) async => http.Response('{"error":"gone"}', 404)),
      );

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException', () async {
      final repo = repoWith(
        MockClient((request) async => http.Response('oops', 500)),
      );

      await expectLater(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException → NoConnectionException', () async {
      final repo = repoWith(
        MockClient((request) async => throw const SocketException('down')),
      );

      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });

    test('lat as a number → BadResponseException, not a crash', () async {
      final repo = repoWith(
        MockClient((request) async => http.Response(brokenUserJson, 200)),
      );

      await expectLater(repo.getById(1), throwsA(isA<BadResponseException>()));
    });
  });
}
