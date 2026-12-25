import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/database.dart';
import '../models/perfume.dart';
import '../models/user.dart';
import '../services/cart_service.dart';
import '../widgets/brand.dart';
import '../widgets/perfume_card.dart';
import '../widgets/rewards_banner.dart';
import '../core/permissions.dart';
import 'my_orders_screen.dart';
import 'perfume_details_screen.dart';
import 'cart_screen.dart';
import 'admin_screen.dart';
import 'login_screen.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.user});
  final AppUser user;
  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  String _category = 'all';
  String _search = '';
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  late Future<List<Perfume>> _future;
  late Future<({int points, int tickets})> _rewards;

  @override
  void initState() {
    super.initState();
    _future = AppDatabase.instance.getPerfumes();
    _rewards = AppDatabase.instance.rewardsOf(widget.user.id ?? 0);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = AppDatabase.instance.getPerfumes(
        category: _category == 'all' ? null : _category,
      );
      _rewards = AppDatabase.instance.rewardsOf(widget.user.id ?? 0);
    });
  }

  /// يفتح صفحة، وعند الرجوع يحدّث المنتجات والنقاط
  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) _reload();
  }

  void _logout() {
    // سلة الزائر تبقى معه بعد تسجيل الدخول
    if (!widget.user.isGuest) context.read<CartService>().clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  /// أيقونة في الشريط السفلي
  Widget _navIcon(IconData icon, String tooltip, VoidCallback onPressed,
          {bool selected = false, int count = 0}) =>
      IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Badge(
          isLabelVisible: count > 0,
          backgroundColor: mint,
          textColor: Colors.white,
          label: Text('$count'),
          child: Icon(icon, size: 26, color: selected ? gold : muted),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BrandTitle(size: 28),
        actions: [
          IconButton(
            tooltip: widget.user.isGuest ? 'تسجيل الدخول' : 'خروج',
            icon: Icon(widget.user.isGuest ? Icons.login_rounded : Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              focusNode: _searchFocus,
              onChanged: (v) => setState(() => _search = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'ابحث عن عطرك',
                prefixIcon: const Icon(Icons.search, color: gold),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: gold),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: gold, width: 2),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                RewardsBanner(rewards: _rewards),
                const SizedBox(height: 18),
                const Text(
                  'مجموعتنا الفاخرة',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ivory, fontSize: 22, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (key, title) in const [
                        ('all', 'الكل'),
                        ('designer', 'مصمم'),
                        ('niche', 'نيش وعود'),
                        ('fresh', 'منعش ورياضي'),
                      ])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(title),
                            selected: _category == key,
                            onSelected: (_) {
                              _category = key;
                              _reload();
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Perfume>>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return Center(child: Text('تعذر تحميل المنتجات: ${snap.error}'));
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator(color: gold));
                    }
                    final items = snap.data!
                        .where((p) =>
                            p.name.toLowerCase().contains(_search) ||
                            p.description.toLowerCase().contains(_search))
                        .toList();
                    if (items.isEmpty) {
                      return const Center(child: Text('لا توجد منتجات مطابقة'));
                    }
                    return Column(
                      children: [
                        for (final p in items)
                          PerfumeCard(
                            perfume: p,
                            onTap: () => _open(PerfumeDetailsScreen(perfume: p)),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: surface,
          border: Border(top: BorderSide(color: Color(0xff47524d))),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Consumer<CartService>(
              builder: (_, cart, __) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navIcon(Icons.home_outlined, 'الرئيسية', () {}, selected: true),
                  _navIcon(Icons.search, 'بحث', _searchFocus.requestFocus),
                  _navIcon(Icons.shopping_bag_outlined, 'السلة',
                      () => _open(CartScreen(user: widget.user)),
                      count: cart.itemCount),
                  if (!widget.user.isGuest)
                    _navIcon(Icons.receipt_long_outlined, 'طلباتي',
                        () => _open(MyOrdersScreen(user: widget.user))),
                  if (widget.user.can(Permission.manageProducts))
                    _navIcon(Icons.admin_panel_settings_outlined, 'لوحة الإدارة',
                        () => _open(AdminScreen(user: widget.user))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
