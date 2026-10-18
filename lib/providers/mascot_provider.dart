import 'package:flutter/material.dart';

class MascotProvider with ChangeNotifier {
  final Set<String> _purchasedItems = {};

  Set<String> get purchasedItems => _purchasedItems;

  void purchaseItem(String itemName) {
    _purchasedItems.add(itemName);
    notifyListeners();
  }

  bool isItemPurchased(String itemName) {
    return _purchasedItems.contains(itemName);
  }
}
