import 'package:flutter_test/flutter_test.dart';
import 'package:where_things_go/core/api/api_exception.dart';
import 'package:where_things_go/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel', () {
    test('load → items from the repository', () async {
      final model = UsersModel(FakeUserRepository());

      await model.load();

      expect(model.items.length, 2);
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });

    test('load → NoConnection sets error', () async {
      final model = UsersModel(FakeUserRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });

    test('cities has every city once', () async {
      final model = UsersModel(FakeUserRepository());

      await model.load();

      expect(model.cities, ['Gwenborough', 'Wisokyburgh']);
    });
  });
}
