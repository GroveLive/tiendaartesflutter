import 'package:flutter/material.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => List.unmodifiable(_items);
  int get count => _items.fold(0, (sum, i) => sum + (i['quantity'] as num).toInt());
  double get total => _items.fold(0, (sum, i) => sum + (i['product'].price * i['quantity']));

  void add(Product product) {
    final existing = _items.indexWhere((i) => i['product'].id == product.id);
    if (existing >= 0) {
      _items[existing]['quantity'] += 1;
    } else {
      _items.add({'product': product, 'quantity': 1});
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.removeWhere((i) => i['product'].id == productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}