import '../models/user.dart';

enum Permission { manageProducts, manageOrders, manageUsers }

extension Access on AppUser {
  static const Map<UserRole, Set<Permission>> _rules = {
    UserRole.admin: {...Permission.values},
    UserRole.customer: {},
  };
  bool can(Permission p) => status == UserStatus.active && _rules[role]!.contains(p);
  void require(Permission p) {
    if (!can(p)) throw Exception('ليس لديك صلاحية');
  }
}
