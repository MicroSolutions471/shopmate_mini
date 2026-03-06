import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/shop.dart';
import '../models/inventory_item.dart';
import '../models/invoice.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('shop_mate.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createInvoiceTables(db);
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE inventory_items ADD COLUMN updatedAt TEXT');
    }
    if (oldVersion < 4) {
      // Recreate table to change supplier column to nullable
      await db.execute(
        'ALTER TABLE inventory_items RENAME TO inventory_items_old',
      );
      await db.execute('''
        CREATE TABLE inventory_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          stock INTEGER NOT NULL,
          supplier TEXT,
          expiry TEXT,
          costPrice REAL NOT NULL,
          sellPrice REAL NOT NULL,
          inStock INTEGER NOT NULL,
          updatedAt TEXT
        )
      ''');
      await db.execute('''
        INSERT INTO inventory_items (id, title, description, stock, supplier, expiry, costPrice, sellPrice, inStock, updatedAt)
        SELECT id, title, description, stock, supplier, expiry, costPrice, sellPrice, inStock, updatedAt FROM inventory_items_old
      ''');
      await db.execute('DROP TABLE inventory_items_old');
    }
    if (oldVersion < 5) {
      await db.execute(
        'ALTER TABLE invoice_items ADD COLUMN costPrice REAL DEFAULT 0.0',
      );
    }
  }

  Future _createInvoiceTables(Database db) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const doubleType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE invoices (
  id $idType,
  date $textType,
  customerName $textType,
  totalAmount $doubleType
)
''');

    await db.execute('''
CREATE TABLE invoice_items (
  id $idType,
  invoiceId $intType,
  inventoryItemId $intType,
  title $textType,
  quantity $intType,
  price $doubleType,
  costPrice $doubleType,
  FOREIGN KEY (invoiceId) REFERENCES invoices (id) ON DELETE CASCADE
)
''');
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textNullableType = 'TEXT';
    const intType = 'INTEGER NOT NULL';
    const doubleType = 'REAL NOT NULL';
    const boolType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE shops (
  id $idType,
  name $textType,
  address $textNullableType
)
''');

    await db.execute('''
CREATE TABLE inventory_items (
  id $idType,
  title $textType,
  description $textType,
  stock $intType,
  supplier $textNullableType,
  expiry $textNullableType,
  costPrice $doubleType,
  sellPrice $doubleType,
  inStock $boolType,
  updatedAt $textNullableType
)
''');

    await _createInvoiceTables(db);
  }

  // --- Shop Operations ---
  Future<Shop?> getShop() async {
    final db = await instance.database;
    final results = await db.query('shops', limit: 1);
    if (results.isNotEmpty) {
      return Shop.fromMap(results.first);
    }
    return null;
  }

  Future<int> insertShop(Shop shop) async {
    final db = await instance.database;
    return await db.insert('shops', shop.toMap());
  }

  Future<int> updateShop(Shop shop) async {
    final db = await instance.database;
    return db.update(
      'shops',
      shop.toMap(),
      where: 'id = ?',
      whereArgs: [shop.id],
    );
  }

  // --- Inventory Operations ---
  Future<List<InventoryItem>> getItems() async {
    final db = await instance.database;
    final results = await db.query('inventory_items', orderBy: 'id DESC');
    return results.map((map) => InventoryItem.fromMap(map)).toList();
  }

  Future<int> insertItem(InventoryItem item) async {
    final db = await instance.database;
    return await db.insert('inventory_items', item.toMap());
  }

  Future<int> updateItem(InventoryItem item) async {
    final db = await instance.database;
    return db.update(
      'inventory_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await instance.database;
    return await db.delete('inventory_items', where: 'id = ?', whereArgs: [id]);
  }

  // --- Invoice Operations ---
  Future<int> insertInvoice(Invoice invoice) async {
    final db = await instance.database;
    int invoiceId = 0;

    await db.transaction((txn) async {
      invoiceId = await txn.insert('invoices', invoice.toMap());

      for (var item in invoice.items) {
        final itemMap = item.toMap();
        itemMap['invoiceId'] = invoiceId;
        await txn.insert('invoice_items', itemMap);
      }
    });

    return invoiceId;
  }

  Future<void> updateInvoice(Invoice invoice) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      // Update main invoice record
      await txn.update(
        'invoices',
        invoice.toMap(),
        where: 'id = ?',
        whereArgs: [invoice.id],
      );

      // Delete existing items for this invoice
      await txn.delete(
        'invoice_items',
        where: 'invoiceId = ?',
        whereArgs: [invoice.id],
      );

      // Insert new items
      for (var item in invoice.items) {
        final itemMap = item.toMap();
        itemMap['invoiceId'] = invoice.id;
        await txn.insert('invoice_items', itemMap);
      }
    });
  }

  Future<List<Invoice>> getInvoices() async {
    final db = await instance.database;
    final invoiceMaps = await db.query('invoices', orderBy: 'id DESC');

    List<Invoice> invoices = [];

    for (var invoiceMap in invoiceMaps) {
      final itemsMap = await db.query(
        'invoice_items',
        where: 'invoiceId = ?',
        whereArgs: [invoiceMap['id']],
      );

      final items = itemsMap.map((map) => InvoiceItem.fromMap(map)).toList();
      invoices.add(Invoice.fromMap(invoiceMap, items));
    }

    return invoices;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
