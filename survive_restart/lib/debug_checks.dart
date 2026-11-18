import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'core/api/api_exception.dart';
import 'features/users/user.dart';
import 'features/users/user_repository.dart';

const user1Json = r'''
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
    "geo": {
      "lat": "-37.3159",
      "lng": "81.1496"
    }
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
''';

void checkModel() {
  final json = jsonDecode(user1Json) as Map<String, dynamic>;
  final user = User.fromJson(json);
  debugPrint('$user');
  debugPrint('phoneDigits: ${user.phoneDigits}');

  final again = User.fromJson(user.toJson());
  debugPrint('round trip equal: ${again == user}');
}

Future<void> checkRepository(UserRepository repo) async {
  final result = await repo.getAll();
  final users = result.items;
  debugPrint('from cache: ${result.fromCache}');
  for (final u in users) {
    debugPrint(u.name);
  }

  try {
    await repo.getById(999);
  } on NotFoundException {
    debugPrint('not found');
  }

  final created = await repo.create(users.first);
  debugPrint('created id: ${created.id}');
}
