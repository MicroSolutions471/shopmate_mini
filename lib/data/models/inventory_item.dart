class InventoryItem {
  int? id;
  String title;
  String description;
  int stock;
  String? supplier;
  final String? expiry;
  final double costPrice;
  final double sellPrice;
  final bool inStock;
  final String? updatedAt;

  InventoryItem({
    this.id,
    required this.title,
    required this.description,
    required this.stock,
    this.supplier,
    this.expiry,
    required this.costPrice,
    required this.sellPrice,
    required this.inStock,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'stock': stock,
      'supplier': supplier,
      'expiry': expiry,
      'costPrice': costPrice,
      'sellPrice': sellPrice,
      'inStock': inStock ? 1 : 0,
      'updatedAt': updatedAt,
    };
  }

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      stock: map['stock'],
      supplier: map['supplier'],
      expiry: map['expiry'],
      costPrice: map['costPrice'],
      sellPrice: map['sellPrice'],
      inStock: map['inStock'] == 1,
      updatedAt: map['updatedAt'],
    );
  }
}
