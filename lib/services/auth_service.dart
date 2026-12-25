import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../data/database.dart';
import '../models/user.dart';

class AuthService {
  static String hash(String value) => sha256.convert(utf8.encode(value)).toString();
  final AppDatabase _db = AppDatabase.instance;
  Future<AppUser> login(String email, String password) async {
    final user = await _db.userByEmail(email);
    if (user == null || user.passwordHash != hash(password)) throw Exception('البريد الإلكتروني أو كلمة المرور غير صحيحة');
    if (user.status == UserStatus.blocked) throw Exception('هذا الحساب موقوف. تواصل مع إدارة المتجر.');
    return user;
  }
  Future<void> register(String name, String email, String password) async {
    if (name.trim().length < 2) throw Exception('اكتب الاسم بشكل صحيح');
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email.trim())) throw Exception('البريد الإلكتروني غير صالح');
    if (password.length < 6) throw Exception('كلمة المرور يجب ألا تقل عن 6 أحرف');
    if (await _db.userByEmail(email) != null) throw Exception('هذا البريد مسجل مسبقاً');
    await _db.register(name.trim(), email, hash(password));
  }
}
