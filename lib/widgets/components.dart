import 'package:flutter/material.dart';
import '../core/permissions.dart';
import '../models/user.dart';
import 'brand.dart';

/// تعرض الصورة كاملة بدون قص
class ProductImage extends StatelessWidget {
  const ProductImage(this.name, {super.key, this.size});
  final String name;
  final double? size;
  @override
  Widget build(BuildContext context) => Container(
        width: size ?? double.infinity,
        height: size ?? double.infinity,
        color: Colors.transparent,
        padding: const EdgeInsets.all(4),
        child: Image.asset('assets/images/$name',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(Icons.local_mall, color: gold)),
      );
}

class PermissionGate extends StatelessWidget {
  const PermissionGate({super.key, required this.user, required this.permission, required this.child});
  final AppUser user;
  final Permission permission;
  final Widget child;
  @override
  Widget build(BuildContext context) => user.can(permission) ? child : const SizedBox.shrink();
}
