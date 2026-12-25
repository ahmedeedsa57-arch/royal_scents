import 'package:flutter/material.dart';
import '../core/rewards.dart';
import '../data/database.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../widgets/brand.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('طلباتي')),
        body: FutureBuilder<List<StoreOrder>>(
          future: AppDatabase.instance.ordersOf(user.id!),
          builder: (_, snap) {
            if (snap.hasError) return const Center(child: Text('تعذر تحميل الطلبات'));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            if (snap.data!.isEmpty) return const Center(child: Text('لا توجد طلبات'));
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final o in snap.data!)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.confirmation_number_outlined, color: gold),
                      title: Text('طلب #${o.id} • ${o.status}'),
                      subtitle: Text(o.status == 'ملغي'
                          ? 'ملغي: لا يدخل السحب ولا يحسب نقاطاً'
                          : 'تذكرة سحب ${Rewards.prize} رقم ${o.id}\n'
                              'نقاط مكتسبة: ${o.pointsEarned} • مستخدمة: ${o.pointsUsed}'),
                      trailing: Text('\$${o.total.toStringAsFixed(2)}'),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}
