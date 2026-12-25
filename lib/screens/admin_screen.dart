import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/database.dart';
import '../models/order.dart';
import '../models/perfume.dart';
import '../models/user.dart';
import '../core/permissions.dart';
import '../widgets/brand.dart';
import '../widgets/components.dart';
import 'product_form_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.user});
  final AppUser user;
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;
  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة تحكم المدير')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('الطلبات'), icon: Icon(Icons.receipt_long)),
                ButtonSegment(value: 1, label: Text('المنتجات'), icon: Icon(Icons.inventory_2)),
                ButtonSegment(value: 2, label: Text('المستخدمون'), icon: Icon(Icons.people)),
              ],
              selected: {_tab},
              onSelectionChanged: (values) => setState(() => _tab = values.first),
            ),
          ),
          Expanded(
            child: _tab == 0
                ? const _OrdersView()
                : _tab == 1
                    ? _ProductsView(user: widget.user, onChanged: _refresh)
                    : const _UsersView(),
          ),
        ],
      ),
    );
  }
}

class _OrdersView extends StatefulWidget {
  const _OrdersView();
  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  late Future<List<StoreOrder>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _future = AppDatabase.instance.getOrders();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<StoreOrder>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطأ في تحميل الطلبات: ${snapshot.error}'));
        }
        final orders = snapshot.data ?? [];
        if (orders.isEmpty) {
          return const Center(child: Text('لا توجد طلبات حتى الآن'));
        }
        return RefreshIndicator(
          onRefresh: () async => setState(_load),
          child: ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final formattedDate = order.createdAt.length >= 16
                  ? order.createdAt.substring(0, 16)
                  : order.createdAt;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ExpansionTile(
                  title: Text('طلب #${order.id ?? ''} • ${order.customerName}'),
                  subtitle: Text('${order.total.toStringAsFixed(2)} USD — ${order.status}'),
                  children: [
                    ListTile(
                      title: Text('الهاتف: ${order.phone}'),
                      subtitle: Text(
                        'العنوان: ${order.address}\nالدفع: ${order.paymentMethod}\nالتاريخ: $formattedDate',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          (jsonDecode(order.itemsJson) as List)
                              .map((item) => '${item['name']} × ${item['quantity']}')
                              .join('\n'),
                        ),
                      ),
                    ),
                    if (order.stars > 0)
                      ListTile(
                        leading: const Icon(Icons.star_rounded, color: gold),
                        title: Text('تقييم الزبون: ${order.stars} من 5'),
                        subtitle: order.note.isEmpty ? null : Text(order.note),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('order_${order.id}_${order.status}'),
                        initialValue: order.status,
                        decoration: const InputDecoration(labelText: 'حالة الطلب'),
                        items: const ['جديد', 'قيد التجهيز', 'تم الشحن', 'مكتمل', 'ملغي']
                            .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                            .toList(),
                        onChanged: (value) async {
                          if (value != null && order.id != null) {
                            await AppDatabase.instance.updateOrderStatus(order.id!, value);
                            if (mounted) setState(_load);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ProductsView extends StatefulWidget {
  const _ProductsView({required this.user, required this.onChanged});
  final AppUser user;
  final VoidCallback onChanged;
  @override
  State<_ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<_ProductsView> {
  late Future<List<Perfume>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _future = AppDatabase.instance.getPerfumes();

  Future<void> _edit([Perfume? p]) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProductFormScreen(user: widget.user, product: p)));
    if (mounted) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Perfume>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطأ في تحميل المنتجات: ${snapshot.error}'));
        }
        final products = snapshot.data ?? [];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: PermissionGate(
                user: widget.user,
                permission: Permission.manageProducts,
                child: GoldButton(text: 'إضافة منتج', icon: Icons.add, onPressed: () => _edit()),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ListTile(
                    leading: ProductImage(product.image, size: 56),
                    onTap: () => _edit(product),
                    title: Text(product.name),
                    subtitle: Text('\$${product.price.toStringAsFixed(2)} • الكمية: ${product.quantity}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () async {
                        if (product.id != null) {
                          await AppDatabase.instance.deletePerfume(widget.user, product.id!);
                          if (mounted) setState(_load);
                          widget.onChanged();
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _UsersView extends StatefulWidget {
  const _UsersView();
  @override
  State<_UsersView> createState() => _UsersViewState();
}

class _UsersViewState extends State<_UsersView> {
  late Future<List<AppUser>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _future = AppDatabase.instance.getUsers();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AppUser>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطأ في تحميل المستخدمين: ${snapshot.error}'));
        }
        final users = snapshot.data ?? [];
        return RefreshIndicator(
          onRefresh: () async => setState(_load),
          child: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Icon(user.role == UserRole.admin ? Icons.admin_panel_settings : Icons.person),
                ),
                title: Text(user.name),
                subtitle: Text('${user.email} • ${user.role.name} • ${user.status.name}'),
                trailing: user.role == UserRole.admin
                    ? null
                    : Switch(
                        value: user.status == UserStatus.active,
                        onChanged: (enabled) async {
                          if (user.id != null) {
                            await AppDatabase.instance.setUserStatus(
                              user.id!,
                              enabled ? 'active' : 'blocked',
                            );
                            if (mounted) setState(_load);
                          }
                        },
                      ),
              );
            },
          ),
        );
      },
    );
  }
}
