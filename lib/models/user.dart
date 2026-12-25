enum UserRole { customer, admin }
enum UserStatus { active, blocked }

class AppUser {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final UserRole role;
  final UserStatus status;

  const AppUser({this.id, required this.name, required this.email,
    required this.passwordHash, this.role = UserRole.customer,
    this.status = UserStatus.active});

  /// زائر يتصفح بدون حساب
  static const guest = AppUser(name: 'زائر', email: '', passwordHash: '');
  bool get isGuest => id == null;

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int?, name: map['name'] as String,
    email: map['email'] as String, passwordHash: map['password_hash'] as String,
    role: (map['role'] as String) == 'admin' ? UserRole.admin : UserRole.customer,
    status: (map['status'] as String) == 'blocked' ? UserStatus.blocked : UserStatus.active,
  );

  Map<String, Object?> toMap() => {
    'id': id, 'name': name, 'email': email, 'password_hash': passwordHash,
    'role': role.name, 'status': status.name,
  };
}
