import 'package:flutter/material.dart';
import '../core/rewards.dart';
import '../data/database.dart';
import '../widgets/brand.dart';
import '../widgets/prize_image.dart';

/// تظهر بعد إتمام الشراء: تذكرة السحب، ثم التقييم والملاحظة
class OrderDoneScreen extends StatefulWidget {
  const OrderDoneScreen({super.key, required this.orderId, required this.points});
  final int orderId;
  final int points;
  @override
  State<OrderDoneScreen> createState() => _OrderDoneScreenState();
}

class _OrderDoneScreenState extends State<OrderDoneScreen> {
  static const _words = ['اضغط على النجوم', 'سيئ', 'مقبول', 'جيد', 'جيد جداً', 'ممتاز'];
  final _note = TextEditingController();
  int _stars = 0;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _backToStore() => Navigator.popUntil(context, (route) => route.isFirst);

  Future<void> _send() async {
    final messenger = ScaffoldMessenger.of(context);
    if (_stars == 0) {
      messenger.showSnackBar(const SnackBar(content: Text('اختر عدد النجوم أولاً')));
      return;
    }
    setState(() => _busy = true);
    try {
      await AppDatabase.instance.saveReview(widget.orderId, _stars, _note.text.trim());
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('شكراً لك، وصلنا تقييمك')));
      _backToStore();
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(const SnackBar(content: Text('تعذر إرسال التقييم، حاول مرة أخرى')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('تم استلام طلبك'),
          automaticallyImplyLeading: false,
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: cardGradient,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold),
              ),
              child: Column(
                children: [
                  const PrizeImage(
                    width: double.infinity,
                    height: 240,
                    alignment: Alignment(0, -0.55),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'دخلت السحب على ${Rewards.prize}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'رقم تذكرتك: ${widget.orderId} • كسبت ${widget.points} نقطة',
                    style: const TextStyle(color: lightGold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'كيف كانت تجربتك معنا؟',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: gold),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i من 5',
                    iconSize: 40,
                    color: gold,
                    icon: Icon(i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded),
                    onPressed: () => setState(() => _stars = i),
                  ),
              ],
            ),
            Text(
              _words[_stars],
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: 'اكتب ملاحظتك هنا (اختياري)',
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 8),
            GoldButton(
              text: _busy ? 'جارٍ الإرسال...' : 'إرسال التقييم',
              icon: Icons.send_rounded,
              onPressed: _busy ? null : _send,
            ),
            TextButton(
              onPressed: _busy ? null : _backToStore,
              child: const Text('تخطي والعودة للمتجر'),
            ),
          ],
        ),
      );
}
