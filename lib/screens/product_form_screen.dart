import 'package:flutter/material.dart';
import '../data/database.dart';
import '../models/category.dart';
import '../models/perfume.dart';
import '../models/user.dart';
import '../widgets/brand.dart';
import '../widgets/components.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, required this.user, this.product});
  final AppUser user;
  final Perfume? product;
  @override
  State<ProductFormScreen> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductFormScreen> {
  late final p = widget.product;
  late final _name = TextEditingController(text: p?.name);
  late final _desc = TextEditingController(text: p?.description);
  late final _price = TextEditingController(text: p?.price.toString());
  late final _qty = TextEditingController(text: p?.quantity.toString());
  late String _category = p?.category ?? 'designer';
  late String _image = p?.image ?? 'logo.png';
  List<Category> _categories = [];
  List<String> _images = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await AppDatabase.instance.getCategories();
    final all = await AppDatabase.instance.getPerfumes();
    if (!mounted) return;
    setState(() {
      _categories = c;
      _images = {'logo.png', _image, ...all.map((e) => e.image)}.toList();
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _price, _qty]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final price = double.tryParse(_price.text.trim());
    final qty = int.tryParse(_qty.text.trim());
    if (_name.text.trim().isEmpty || price == null || price <= 0 || qty == null || qty < 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تأكد من الاسم والسعر والكمية')));
      return;
    }
    await AppDatabase.instance.savePerfume(widget.user, Perfume(
        id: p?.id, name: _name.text.trim(), description: _desc.text.trim(),
        image: _image, category: _category, price: price, quantity: qty));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(p == null ? 'إضافة منتج' : 'تعديل منتج')),
        body: _categories.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.all(16), children: [
                SizedBox(height: 180, child: ProductImage(_image)),
                DropdownButtonFormField<String>(
                  initialValue: _image,
                  decoration: const InputDecoration(labelText: 'الصورة'),
                  items: [for (final i in _images) DropdownMenuItem(value: i, child: Text(i))],
                  onChanged: (v) => setState(() => _image = v!),
                ),
                for (final f in [(_name, 'الاسم'), (_desc, 'الوصف'), (_price, 'سعر عبوة 50 مل'), (_qty, 'الكمية')]) ...[
                  const SizedBox(height: 10),
                  AppField(controller: f.$1, label: f.$2),
                ],
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'القسم'),
                  items: [for (final c in _categories) DropdownMenuItem(value: c.key, child: Text(c.title))],
                  onChanged: (v) => _category = v!,
                ),
                const SizedBox(height: 16),
                GoldButton(text: 'حفظ', icon: Icons.save, onPressed: _save),
              ]),
      );
}
