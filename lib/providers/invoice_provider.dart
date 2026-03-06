import 'package:flutter/foundation.dart';
import '../data/local/db_helper.dart';
import '../data/models/invoice.dart';
import '../data/models/inventory_item.dart';
import 'inventory_provider.dart';
import 'package:intl/intl.dart';

enum ChartTimeRange { thisMonth, sixMonths, lastYear, allTime }

class ChartDataPoint {
  final String label;
  final double sales;
  final double profit;
  final double cost;

  ChartDataPoint({
    required this.label,
    required this.sales,
    required this.profit,
    required this.cost,
  });
}

class InvoiceProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Invoice> _invoices = [];
  bool _isLoading = false;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;

  Future<void> loadInvoices() async {
    _isLoading = true;
    notifyListeners();

    _invoices = await _dbHelper.getInvoices();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createInvoice(
    Invoice invoice,
    InventoryProvider inventoryProvider,
  ) async {
    _isLoading = true;
    notifyListeners();

    // Insert Invoice into DB
    await _dbHelper.insertInvoice(invoice);

    // Deduct stock levels in Inventory
    for (var invoiceItem in invoice.items) {
      final inventoryItem = inventoryProvider.items.firstWhere(
        (val) => val.id == invoiceItem.inventoryItemId,
      );

      final updatedStock = inventoryItem.stock - invoiceItem.quantity;
      final updatedInStock = updatedStock > 0;

      final updatedItem = InventoryItem(
        id: inventoryItem.id,
        title: inventoryItem.title,
        description: inventoryItem.description,
        stock: updatedStock,
        supplier: inventoryItem.supplier,
        expiry: inventoryItem.expiry,
        costPrice: inventoryItem.costPrice,
        sellPrice: inventoryItem.sellPrice,
        inStock: updatedInStock,
      );

      await inventoryProvider.updateItem(updatedItem);
    }

    await loadInvoices();
  }

  Future<void> updateInvoice(
    Invoice updatedInvoice,
    Invoice originalInvoice,
    InventoryProvider inventoryProvider,
  ) async {
    _isLoading = true;
    notifyListeners();

    // 1. Restore stock for original items
    for (var oldItem in originalInvoice.items) {
      final inventoryItem = inventoryProvider.items.firstWhere(
        (val) => val.id == oldItem.inventoryItemId,
      );
      final restoredStock = inventoryItem.stock + oldItem.quantity;

      final updatedItem = InventoryItem(
        id: inventoryItem.id,
        title: inventoryItem.title,
        description: inventoryItem.description,
        stock: restoredStock,
        supplier: inventoryItem.supplier,
        expiry: inventoryItem.expiry,
        costPrice: inventoryItem.costPrice,
        sellPrice: inventoryItem.sellPrice,
        inStock: restoredStock > 0,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await inventoryProvider.updateItem(updatedItem);
    }

    // 2. Insert updated invoice into DB
    await _dbHelper.updateInvoice(updatedInvoice);

    // 3. Deduct stock levels for new items (using fresh provider data)
    await inventoryProvider.loadItems(); // Ensure we have updated stock
    for (var newItem in updatedInvoice.items) {
      final inventoryItem = inventoryProvider.items.firstWhere(
        (val) => val.id == newItem.inventoryItemId,
      );

      final updatedStock = inventoryItem.stock - newItem.quantity;
      final updatedItem = InventoryItem(
        id: inventoryItem.id,
        title: inventoryItem.title,
        description: inventoryItem.description,
        stock: updatedStock,
        supplier: inventoryItem.supplier,
        expiry: inventoryItem.expiry,
        costPrice: inventoryItem.costPrice,
        sellPrice: inventoryItem.sellPrice,
        inStock: updatedStock > 0,
        updatedAt: DateTime.now().toIso8601String(),
      );

      await inventoryProvider.updateItem(updatedItem);
    }

    await loadInvoices();
  }

  List<ChartDataPoint> getChartData(ChartTimeRange range) {
    if (_invoices.isEmpty) return [];

    final now = DateTime.now();
    DateTime startDate;
    String Function(DateTime) labelFormat;
    int steps;
    DateTime Function(DateTime, int) stepIncrement;

    switch (range) {
      case ChartTimeRange.thisMonth:
        startDate = DateTime(now.year, now.month, 1);
        labelFormat = (d) => d.day.toString();
        steps = now.day;
        stepIncrement = (d, i) => d.add(Duration(days: i));
        break;
      case ChartTimeRange.sixMonths:
        startDate = DateTime(now.year, now.month - 5, 1);
        labelFormat = (d) => DateFormat('MMM').format(d);
        steps = 6;
        stepIncrement = (d, i) => DateTime(d.year, d.month + i, 1);
        break;
      case ChartTimeRange.lastYear:
        startDate = DateTime(now.year, now.month - 11, 1);
        labelFormat = (d) => DateFormat('MMM').format(d);
        steps = 12;
        stepIncrement = (d, i) => DateTime(d.year, d.month + i, 1);
        break;
      case ChartTimeRange.allTime:
        if (_invoices.isEmpty) return [];
        final firstInvoice = _invoices.last; // Sorted by ID DESC
        final firstDate = DateFormat('dd/MM/yyyy').parse(firstInvoice.date);
        startDate = DateTime(firstDate.year, firstDate.month, 1);
        labelFormat = (d) => DateFormat('MMM yy').format(d);

        int months =
            (now.year - startDate.year) * 12 + now.month - startDate.month + 1;
        steps = months;
        stepIncrement = (d, i) => DateTime(d.year, d.month + i, 1);
        break;
    }

    List<ChartDataPoint> points = [];
    for (int i = 0; i < steps; i++) {
      final currentStepDate = stepIncrement(startDate, i);
      double sales = 0;
      double cost = 0;
      double profit = 0;

      for (var invoice in _invoices) {
        final invoiceDate = DateFormat('dd/MM/yyyy').parse(invoice.date);
        bool isSamePeriod = false;

        if (range == ChartTimeRange.thisMonth) {
          isSamePeriod =
              invoiceDate.year == currentStepDate.year &&
              invoiceDate.month == currentStepDate.month &&
              invoiceDate.day == currentStepDate.day;
        } else {
          isSamePeriod =
              invoiceDate.year == currentStepDate.year &&
              invoiceDate.month == currentStepDate.month;
        }

        if (isSamePeriod) {
          sales += invoice.totalAmount;
          for (var item in invoice.items) {
            cost += (item.costPrice * item.quantity);
          }
        }
      }
      profit = sales - cost;
      points.add(
        ChartDataPoint(
          label: labelFormat(currentStepDate),
          sales: sales,
          profit: profit,
          cost: cost,
        ),
      );
    }

    return points;
  }
}
