import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  List<String> get cities {
    final result = <String>[];
    for (final u in items) {
      if (!result.contains(u.address.city)) {
        result.add(u.address.city);
      }
    }
    return result;
  }

  List<User> usersIn(String? city) {
    if (city == null) return items;
    return items.where((u) => u.address.city == city).toList();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> addUser(String name, String username, String email) async {
    final draft = User(
      id: 0,
      name: name,
      username: username,
      email: email,
      phone: '',
      website: null,
      address: const Address(
        street: '',
        suite: '',
        city: '',
        zipcode: '',
        geo: Geo(lat: 0, lng: 0),
      ),
      company: (name: '', catchPhrase: ''),
    );
    final created = await _repo.create(draft);
    items = [created, ...items];
    notifyListeners();
  }
}
