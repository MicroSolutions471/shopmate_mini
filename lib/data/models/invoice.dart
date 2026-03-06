class InvoiceItem {
  final int? id;
  final int invoiceId;
  final int inventoryItemId;
  final String title;
  final int quantity;
  final double price;
  final double costPrice;

  InvoiceItem({
    this.id,
    required this.invoiceId,
    required this.inventoryItemId,
    required this.title,
    required this.quantity,
    required this.price,
    required this.costPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoiceId': invoiceId,
      'inventoryItemId': inventoryItemId,
      'title': title,
      'quantity': quantity,
      'price': price,
      'costPrice': costPrice,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id'],
      invoiceId: map['invoiceId'],
      inventoryItemId: map['inventoryItemId'],
      title: map['title'],
      quantity: map['quantity'],
      price: map['price'],
      costPrice: map['costPrice'] ?? 0.0,
    );
  }
}

class Invoice {
  final int? id;
  final String date;
  final String customerName;
  final double totalAmount;
  final List<InvoiceItem> items;

  Invoice({
    this.id,
    required this.date,
    required this.customerName,
    required this.totalAmount,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'customerName': customerName,
      'totalAmount': totalAmount,
    };
  }

  factory Invoice.fromMap(Map<String, dynamic> map, List<InvoiceItem> items) {
    return Invoice(
      id: map['id'],
      date: map['date'],
      customerName: map['customerName'],
      totalAmount: map['totalAmount'],
      items: items,
    );
  }
}
