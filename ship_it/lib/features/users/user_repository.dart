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
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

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
    final json = await _api.get(Uri.https(_api.host, '/users'));
    try {
      final list = json as List<dynamic>;
      return list.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
    } on TypeError catch (e) {
      throw BadResponseException('users: $e');
    } on FormatException catch (e) {
      throw BadResponseException('users: $e');
    }
  }

  @override
  Future<User> getById(int id) async {
    final json = await _api.get(Uri.https(_api.host, '/users/$id'));
    try {
      return User.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('users/$id: $e');
    } on FormatException catch (e) {
      throw BadResponseException('users/$id: $e');
    }
  }

  @override
  Future<User> create(User draft) async {
    final json = await _api.post(
      Uri.https(_api.host, '/users'),
      draft.toJson(),
    );
    try {
      return User.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('create user: $e');
    } on FormatException catch (e) {
      throw BadResponseException('create user: $e');
    }
  }
}
