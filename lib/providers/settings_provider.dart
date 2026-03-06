import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const String _lowStockThresholdKey = 'low_stock_threshold';
  static const String _receiptFooterKey = 'receipt_footer';

  int _lowStockThreshold = 5;
  String _receiptFooter = 'Thank you for shopping!';

  int get lowStockThreshold => _lowStockThreshold;
  String get receiptFooter => _receiptFooter;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _lowStockThreshold = prefs.getInt(_lowStockThresholdKey) ?? 5;
    _receiptFooter =
        prefs.getString(_receiptFooterKey) ?? 'Thank you for shopping!';
    notifyListeners();
  }

  Future<void> setLowStockThreshold(int threshold) async {
    if (threshold < 0) return;
    _lowStockThreshold = threshold;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lowStockThresholdKey, threshold);
  }

  Future<void> setReceiptFooter(String footer) async {
    _receiptFooter = footer;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_receiptFooterKey, footer);
  }
}
