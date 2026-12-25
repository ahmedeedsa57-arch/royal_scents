import 'package:flutter/foundation.dart';
import '../models/perfume.dart';

class CartLine {
  CartLine(this.perfume, this.size);
  final Perfume perfume;
  final BottleSize size;
  int _quantity = 1; // كبسلة: لا تتغير الكمية إلا من CartService

  int get quantity => _quantity;
  double get price => perfume.priceOf(size);
  double get subtotal => price * _quantity;
}

class CartService extends ChangeNotifier {
  // المفتاح = رقم العطر + الحجم، فكل عبوة لها سطر مستقل
  final Map<String, CartLine> _lines = {};

  String _key(Perfume p, BottleSize s) => '${p.id}-${s.ml}';

  List<CartLine> get lines => _lines.values.toList();
  int get itemCount => _lines.values.fold(0, (sum, l) => sum + l.quantity);
  double get total => _lines.values.fold(0, (sum, l) => sum + l.subtotal);

  /// ترجع false إذا انتهت الكمية المتوفرة من هذا العطر
  bool add(Perfume p, BottleSize size) {
    final inCart = _lines.values
        .where((l) => l.perfume.id == p.id)
        .fold<int>(0, (sum, l) => sum + l.quantity);
    if (inCart >= p.quantity) return false;

    final line = _lines[_key(p, size)];
    if (line == null) {
      _lines[_key(p, size)] = CartLine(p, size);
    } else {
      line._quantity++;
    }
    notifyListeners();
    return true;
  }

  void decrease(CartLine line) {
    if (line._quantity <= 1) {
      remove(line);
      return;
    }
    line._quantity--;
    notifyListeners();
  }

  void remove(CartLine line) {
    _lines.remove(_key(line.perfume, line.size));
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
