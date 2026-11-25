import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? token, this.email}) {
    _token = token;
  }

  final SecureStore _store;
  String? _token;
  String? email;

  bool get signedIn => _token != null;
  String? get token => _token;

  Future<void> login(String email, String password) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (password.length < 8) {
      throw Exception('Password is too short');
    }
    final token = 'tok_${email.hashCode}';
    await _store.saveToken(token);
    await _store.saveEmail(email);
    _token = token;
    this.email = email;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    email = null;
    notifyListeners();
  }
}
