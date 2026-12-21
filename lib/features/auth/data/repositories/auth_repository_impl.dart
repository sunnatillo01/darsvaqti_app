import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';

import '../../domain/repositories/auth_repository.dart';

/// Hive'da saqlaydi. Parolning o'zi emas, faqat `sha256(salt:parol)` yoziladi.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._box);
  final Box<dynamic> _box;

  static const boxName = 'auth';
  static const _kName = 'name';
  static const _kSalt = 'salt';
  static const _kHash = 'hash';

  @override
  String? get name => _box.get(_kName) as String?;

  @override
  Future<void> register({required String name, required String password}) {
    final rnd = Random.secure();
    final salt = base64UrlEncode(List.generate(16, (_) => rnd.nextInt(256)));
    return _box.putAll({_kName: name, _kSalt: salt, _kHash: _hash(password, salt)});
  }

  @override
  bool verify(String password) {
    final salt = _box.get(_kSalt) as String?;
    final hash = _box.get(_kHash) as String?;
    return salt != null && hash != null && _hash(password, salt) == hash;
  }

  @override
  Future<void> reset() => _box.clear();

  static String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
}
