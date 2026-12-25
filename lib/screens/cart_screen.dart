import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/rewards.dart';
import '../data/database.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../services/cart_service.dart';
import '../widgets/brand.dart';
import 'login_screen.dart';
import 'order_done_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سلة المشتريات')),
      body: Consumer<CartService>(
        builder: (context, cart, _) {
          if (cart.lines.isEmpty) {
            return const Center(child: Text('سلة المشتريات فارغة'));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: cart.lines.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (_, i) {
                    final line = cart.lines[i];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/${line.perfume.image}',
                          width: 58,
                          height: 65,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(Icons.local_mall),
                        ),
                      ),
                      title: Text(line.perfume.displayName),
                      subtitle: Text('${line.size.ml} مل • \$${line.price.toStringAsFixed(2)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => cart.decrease(line),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${line.quantity}'),
                          IconButton(
                            onPressed: () => cart.add(line.perfume, line.size),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          IconButton(
                            onPressed: () => cart.remove(line),
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    _totalRow('الإجمالي', cart.total, big: true),
                    const SizedBox(height: 12),
                    GoldButton(
                      text: user.isGuest ? 'سجّل الدخول لإتمام الطلب' : 'متابعة إلى إتمام الطلب',
                      icon: user.isGuest ? Icons.login : Icons.payment,
                      onPressed: () => user.isGuest
                          ? Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                              (_) => false,
                            )
                          : Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => CheckoutScreen(user: user)),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Widget _totalRow(String label, double total, {bool big = false}) => Row(
      children: [
        Text(label, style: TextStyle(fontSize: big ? 19 : 15, fontWeight: FontWeight.bold)),
        const Spacer(),
        Text(
          '\$${total.toStringAsFixed(2)}',
          style: TextStyle(fontSize: big ? 22 : 16, color: gold, fontWeight: FontWeight.bold),
        ),
      ],
    );

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.user});
  final AppUser user;
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  String _payment = 'الدفع عند الاستلام';
  bool _busy = false;
  bool _usePoints = false;
  int _balance = 0;

  @override
  void initState() {
    super.initState();
    _name.text = widget.user.name;
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    final rewards = await AppDatabase.instance.rewardsOf(widget.user.id!);
    if (mounted) setState(() => _balance = rewards.points);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final cart = context.read<CartService>();
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty || _address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تعبئة جميع بيانات التوصيل')),
      );
      return;
    }
    if (cart.lines.isEmpty) return;

    final points = _usePoints ? Rewards.usable(_balance, cart.total) : 0;
    final paid = cart.total - Rewards.discount(points);
    setState(() => _busy = true);
    try {
      final items = cart.lines
          .map((l) => {
                'productId': l.perfume.id,
                'name': '${l.perfume.name} ${l.size.ml}ml',
                'price': l.price,
                'quantity': l.quantity,
              })
          .toList();

      final ticket = await AppDatabase.instance.placeOrder(
        StoreOrder(
          userId: widget.user.id ?? 0,
          customerName: _name.text.trim(),
          phone: _phone.text.trim(),
          address: _address.text.trim(),
          paymentMethod: _payment,
          status: 'جديد',
          createdAt: DateTime.now().toIso8601String(),
          total: paid,
          pointsUsed: points,
          itemsJson: jsonEncode(items),
        ),
      );
      cart.clear();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDoneScreen(orderId: ticket, points: Rewards.earned(paid)),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر حفظ الطلب: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب Checkout')),
      body: Consumer<CartService>(
        builder: (context, cart, _) {
          final points = Rewards.usable(_balance, cart.total);
          final discount = _usePoints ? Rewards.discount(points) : 0.0;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'بيانات التوصيل',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: gold),
              ),
              const SizedBox(height: 16),
              AppField(controller: _name, label: 'الاسم الكامل', icon: Icons.person),
              const SizedBox(height: 12),
              AppField(
                controller: _phone,
                label: 'رقم الهاتف',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              AppField(controller: _address, label: 'العنوان بالتفصيل', icon: Icons.location_on),
              const SizedBox(height: 22),
              const Text(
                'طريقة الدفع',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: gold),
              ),
              RadioGroup<String>(
                groupValue: _payment,
                onChanged: (v) {
                  if (v != null) setState(() => _payment = v);
                },
                child: const Column(
                  children: [
                    RadioListTile<String>(
                      value: 'الدفع عند الاستلام',
                      title: Text('الدفع عند الاستلام'),
                    ),
                    RadioListTile<String>(
                      value: 'تحويل مصرفي (تأكيد يدوي)',
                      title: Text('تحويل مصرفي (تأكيد يدوي)'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 28),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.stars_rounded, color: gold),
                title: const Text('استخدام نقاطي'),
                subtitle: Text(_balance == 0
                    ? 'ليس لديك نقاط بعد'
                    : 'رصيدك $_balance نقطة، خصم \$${Rewards.discount(points).toStringAsFixed(2)}'),
                value: _usePoints,
                onChanged: _balance == 0 ? null : (v) => setState(() => _usePoints = v),
              ),
              if (discount > 0) _totalRow('خصم النقاط', discount),
              _totalRow('المجموع', cart.total - discount, big: true),
              const SizedBox(height: 20),
              GoldButton(
                text: _busy ? 'جارٍ تأكيد الطلب...' : 'تأكيد وإرسال الطلب',
                icon: Icons.check_circle,
                onPressed: _busy ? null : _confirm,
              ),
              const SizedBox(height: 10),
              const Text(
                'ملاحظة: هذا نموذج تجريبي محلي؛ لا تتم معالجة أي دفعة إلكترونية.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }
}
