import 'base_model.dart';

/// العبوات الثلاث: الحجم بالمل، ونسبة السعر من سعر عبوة 50 مل
enum BottleSize {
  ml50(50, 1),
  ml75(75, 1.35),
  ml100(100, 1.65);

  const BottleSize(this.ml, this.factor);
  final int ml;
  final double factor;
}

class Perfume extends BaseModel {
  final String name, description, image, category;
  final double price; // سعر عبوة 50 مل
  final bool active;
  final int quantity;

  const Perfume({
    int? id,
    required this.name,
    required this.description,
    required this.image,
    required this.category,
    required this.price,
    this.active = true,
    this.quantity = 10,
  }) : super(id);

  bool get inStock => quantity > 0;

  /// الاسم مع علامة تمنع انعكاس الأسماء التي تبدأ برقم
  String get displayName => '\u200E$name';

  double priceOf(BottleSize size) =>
      size == BottleSize.ml50 ? price : (price * size.factor).roundToDouble();

  factory Perfume.fromMap(Map<String, Object?> m) => Perfume(
        id: m['id'] as int?,
        name: m['name'] as String,
        description: m['description'] as String,
        image: m['image'] as String,
        category: m['category'] as String,
        price: (m['price'] as num).toDouble(),
        active: (m['active'] as int? ?? 1) == 1,
        quantity: m['quantity'] as int? ?? 0,
      );

  @override
  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'image': image,
        'category': category,
        'price': price,
        'active': active ? 1 : 0,
        'quantity': quantity,
      };
}
