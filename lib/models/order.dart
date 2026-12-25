class StoreOrder {
  final int? id;
  final int userId;
  final String customerName, phone, address, paymentMethod, status, createdAt;
  final double total;
  final String itemsJson;
  final int pointsEarned, pointsUsed;
  final int stars; // 0 = لم يقيّم بعد
  final String note;

  const StoreOrder({
    this.id,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.total,
    required this.itemsJson,
    this.pointsEarned = 0,
    this.pointsUsed = 0,
    this.stars = 0,
    this.note = '',
  });

  factory StoreOrder.fromMap(Map<String, Object?> m) => StoreOrder(
        id: m['id'] as int?,
        userId: m['user_id'] as int,
        customerName: m['customer_name'] as String,
        phone: m['phone'] as String,
        address: m['address'] as String,
        paymentMethod: m['payment_method'] as String,
        status: m['status'] as String,
        createdAt: m['created_at'] as String,
        total: (m['total'] as num).toDouble(),
        itemsJson: m['items_json'] as String,
        pointsEarned: m['points_earned'] as int? ?? 0,
        pointsUsed: m['points_used'] as int? ?? 0,
        stars: m['stars'] as int? ?? 0,
        note: m['note'] as String? ?? '',
      );
}
