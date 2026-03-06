import 'package:flutter/material.dart';
import '../data/local/db_helper.dart';
import '../data/models/inventory_item.dart';

class InventoryProvider with ChangeNotifier {
  List<InventoryItem> _items = [];
  bool _isLoading = true;
  String _searchQuery = '';

  List<InventoryItem> get items {
    if (_searchQuery.isEmpty) return _items;
    final query = _searchQuery.toLowerCase();
    return _items
        .where(
          (item) =>
              item.title.toLowerCase().contains(query) ||
              (item.supplier?.toLowerCase().contains(query) ?? false),
        )
        .toList();
  }

  List<InventoryItem> get lowStockItems =>
      _items.where((i) => i.stock > 0 && i.stock <= 5).toList();
  List<InventoryItem> get outOfStockItems =>
      _items.where((i) => i.stock == 0 || !i.inStock).toList();

  int get totalUniqueItems => _items.length;
  int get totalStockQuantity => _items.fold(0, (sum, item) => sum + item.stock);
  double get totalInventoryValue =>
      _items.fold(0.0, (sum, item) => sum + (item.costPrice * item.stock));

  bool get isLoading => _isLoading;

  InventoryProvider() {
    loadItems();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();

    _items = await DatabaseHelper.instance.getItems();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem(InventoryItem item) async {
    await DatabaseHelper.instance.insertItem(item);
    await loadItems();
  }

  Future<void> updateItem(InventoryItem item) async {
    await DatabaseHelper.instance.updateItem(item);
    await loadItems();
  }

  Future<void> deleteItem(int id) async {
    await DatabaseHelper.instance.deleteItem(id);
    await loadItems();
  }
}
