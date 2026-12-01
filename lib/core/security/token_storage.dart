import 'dart:async' as async;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

typedef SessionUserMap = Map<String, String?>;

class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'unsaac_session_token';
  static const _userCodeKey = 'unsaac_user_code';
  static const _userRoleKey = 'unsaac_user_role';

  static async.Future<void> saveSession({
    required String token,
    required String codigo,
    required String rol,
  }) async {
    await async.Future.wait([
      _storage.write(key: _tokenKey, value: token),
      _storage.write(key: _userCodeKey, value: codigo),
      _storage.write(key: _userRoleKey, value: rol),
    ]);
  }

  static async.Future<String?> getToken() {
    return _storage.read(key: _tokenKey);
  }

  static async.Future<SessionUserMap> getSavedUser() async {
    final codigo = await _storage.read(key: _userCodeKey);
    final rol = await _storage.read(key: _userRoleKey);
    return {'codigo': codigo, 'rol': rol};
  }

  static async.Future<void> clear() async {
    await async.Future.wait([
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _userCodeKey),
      _storage.delete(key: _userRoleKey),
    ]);
  }
}