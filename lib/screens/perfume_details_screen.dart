import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/perfume.dart';
import '../services/cart_service.dart';
import '../widgets/brand.dart';

/// تفاصيل العطر: صورة كبيرة، المكونات، العبوة، والإضافة للسلة
class PerfumeDetailsScreen extends StatefulWidget {
  const PerfumeDetailsScreen({super.key, required this.perfume});
  final Perfume perfume;
  @override
  State<PerfumeDetailsScreen> createState() => _PerfumeDetailsScreenState();
}

class _PerfumeDetailsScreenState extends State<PerfumeDetailsScreen> {
  BottleSize _size = BottleSize.ml50;

  void _addToCart() {
    final added = context.read<CartService>().add(widget.perfume, _size);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 1),
        content: Text(added ? 'أضيفت عبوة ${_size.ml} مل إلى السلة' : 'الكمية المتوفرة انتهت'),
      ));
  }

  /// صندوق صغير بحدود، للمكونات والعبوات
  Widget _box(String text, {bool selected = false, VoidCallback? onTap}) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Material(
            color: selected ? emerald : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: selected ? gold : const Color(0xff55635d)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: SizedBox(
                height: 58,
                child: Center(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: const TextStyle(color: ivory, fontSize: 14),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 12),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.w500),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final perfume = widget.perfume;
    return Scaffold(
      appBar: AppBar(title: Text(perfume.displayName)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        children: [
          Center(
            child: Container(
              width: 264,
              height: 330,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(color: Color(0x883a9a78), blurRadius: 70, spreadRadius: 4),
                ],
                image: DecorationImage(
                  image: AssetImage('assets/images/${perfume.image}'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _title('مكونات العطر'),
          Row(children: [for (final note in perfume.description.split(' • ')) _box(note)]),
          _title('اختر العبوة'),
          Row(
            children: [
              for (final s in BottleSize.values)
                _box(
                  '${s.ml} مل',
                  selected: s == _size,
                  onTap: () => setState(() => _size = s),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: GoldButton(
                  text: perfume.inStock ? 'أضف إلى السلة' : 'نفدت الكمية',
                  icon: Icons.shopping_bag_outlined,
                  onPressed: perfume.inStock ? _addToCart : null,
                ),
              ),
              const SizedBox(width: 20),
              Text(
                '\$${perfume.priceOf(_size).toStringAsFixed(0)}',
                style: const TextStyle(color: gold, fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
