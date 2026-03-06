import 'package:flutter/material.dart';
import '../data/local/db_helper.dart';
import '../data/models/shop.dart';

class ShopProvider with ChangeNotifier {
  Shop? _shop;
  bool _isLoading = true;

  Shop? get shop => _shop;
  bool get isLoading => _isLoading;
  bool get hasShopSetup => _shop != null;

  ShopProvider() {
    _loadShop();
  }

  Future<void> _loadShop() async {
    _isLoading = true;
    notifyListeners();

    _shop = await DatabaseHelper.instance.getShop();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> setupShop({required String name, String? address}) async {
    final newShop = Shop(name: name, address: address);
    await DatabaseHelper.instance.insertShop(newShop);
    _shop = await DatabaseHelper.instance.getShop();
    notifyListeners();
  }

  Future<void> updateShop({required String name, String? address}) async {
    if (_shop != null) {
      _shop!.name = name;
      _shop!.address = address;
      await DatabaseHelper.instance.updateShop(_shop!);
      notifyListeners();
    }
  }
}
