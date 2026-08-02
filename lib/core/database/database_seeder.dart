import 'package:isar_community/isar.dart';
import 'package:mobile_app_bunda/core/database/models/product.dart';
import 'package:mobile_app_bunda/core/database/models/stock_log.dart';
import 'package:mobile_app_bunda/core/database/models/transaction.dart';

class DatabaseSeeder {
  static Future<void> seed(Isar isar) async {
    final count = await isar.products.count();
    if (count > 0) return; // Data already exists

    final products = [
      Product()
        ..name = 'Bayam Ikat'
        ..purchasePrice = 2000
        ..sellingPrice = 3500
        ..stockQuantity = 20.0
        ..unit = 'pcs'
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now(),
      Product()
        ..name = 'Wortel Impor'
        ..purchasePrice = 10000
        ..sellingPrice = 15000
        ..stockQuantity = 10.0
        ..unit = 'kg'
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now(),
      Product()
        ..name = 'Cabai Rawit Merah'
        ..purchasePrice = 8000
        ..sellingPrice = 12000
        ..stockQuantity = 500.0
        ..unit = 'gram'
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now(),
      Product()
        ..name = 'Bawang Merah Super'
        ..purchasePrice = 15000
        ..sellingPrice = 22000
        ..stockQuantity = 5.0
        ..unit = 'kg'
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now(),
      Product()
        ..name = 'Tomat Segar'
        ..purchasePrice = 7000
        ..sellingPrice = 10000
        ..stockQuantity = 8.0
        ..unit = 'kg'
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now(),
      Product()
        ..name = 'Kangkung Segar'
        ..purchasePrice = 1500
        ..sellingPrice = 3000
        ..stockQuantity = 15.0
        ..unit = 'pcs'
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now(),
    ];

    await isar.writeTxn(() async {
      await isar.products.putAll(products);

      final stockLogs = products.map((product) {
        return StockLog()
          ..product.value = product
          ..timestamp = DateTime.now()
          ..type = StockLogType.stockIn
          ..quantity = product.stockQuantity
          ..purchasePrice = product.purchasePrice
          ..notes = 'Initial stock seeding';
      }).toList();

      await isar.stockLogs.putAll(stockLogs);
      
      for (var log in stockLogs) {
        await log.product.save();
      }

      // Add a sample transaction
      final sampleTransaction = Transaction()
        ..timestamp = DateTime.now().subtract(const Duration(days: 1))
        ..totalAmount = (products[0].sellingPrice * 2) + (products[1].sellingPrice * 1)
        ..totalProfit = ((products[0].sellingPrice - products[0].purchasePrice) * 2) + ((products[1].sellingPrice - products[1].purchasePrice) * 1)
        ..items = [
          TransactionItem()
            ..productId = products[0].id
            ..productName = products[0].name
            ..quantity = 2.0
            ..purchasePrice = products[0].purchasePrice
            ..sellingPrice = products[0].sellingPrice
            ..subtotalAmount = products[0].sellingPrice * 2
            ..subtotalProfit = (products[0].sellingPrice - products[0].purchasePrice) * 2,
          TransactionItem()
            ..productId = products[1].id
            ..productName = products[1].name
            ..quantity = 1.0
            ..purchasePrice = products[1].purchasePrice
            ..sellingPrice = products[1].sellingPrice
            ..subtotalAmount = products[1].sellingPrice * 1
            ..subtotalProfit = (products[1].sellingPrice - products[1].purchasePrice) * 1,
        ];

      await isar.transactions.put(sampleTransaction);
    });
  }
}
