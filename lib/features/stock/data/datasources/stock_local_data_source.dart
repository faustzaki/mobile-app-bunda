import 'package:isar_community/isar.dart';
import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';

abstract class StockLocalDataSource {
  Future<List<Product>> getProducts({DateTime? date});
  Future<Product?> getProductById(int id);
  Future<void> addProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(int id);
  Future<void> updateStock(int productId, double quantityChange, int? purchasePrice, StockLogType type, String? notes, {DateTime? timestamp});
  Future<bool> hasStockUpdates(int productId);
  Future<List<StockLog>> getStockLogsForProduct(int productId);
}

class StockLocalDataSourceImpl implements StockLocalDataSource {
  final Isar db;

  StockLocalDataSourceImpl(this.db);

  @override
  Future<List<Product>> getProducts({DateTime? date}) async {
    if (date != null) {
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
      return await db.products.filter()
        .createdAtLessThan(endOfDay, include: true)
        .findAll();
    }
    return await db.products.where().findAll();
  }

  @override
  Future<Product?> getProductById(int id) async {
    return await db.products.get(id);
  }

  @override
  Future<void> addProduct(Product product) async {
    await db.writeTxn(() async {
      final isNew = product.id == Isar.autoIncrement;
      final existingStock = isNew ? 0.0 : (await db.products.get(product.id))?.stockQuantity ?? 0.0;
      final diff = product.stockQuantity - existingStock;

      await db.products.put(product);
      
      if (diff > 0) {
        final log = StockLog()
          ..product.value = product
          ..timestamp = product.createdAt ?? DateTime.now()
          ..type = StockLogType.stockIn
          ..quantity = diff
          ..purchasePrice = product.purchasePrice
          ..notes = isNew ? 'Stok Masuk (Kalkulator Porsi)' : 'Restok (Kalkulator Porsi)';
          
        await db.stockLogs.put(log);
        await log.product.save();
      }
    });
  }

  @override
  Future<void> updateProduct(Product product) async {
    await db.writeTxn(() async {
      await db.products.put(product);
    });
  }

  @override
  Future<void> deleteProduct(int id) async {
    await db.writeTxn(() async {
      await db.products.delete(id);
    });
  }

  @override
  Future<void> updateStock(
    int productId, 
    double quantityChange, 
    int? purchasePrice, 
    StockLogType type, 
    String? notes,
    {DateTime? timestamp}
  ) async {
    await db.writeTxn(() async {
      final product = await db.products.get(productId);
      if (product != null) {
        // Update product stock quantity
        product.stockQuantity += quantityChange;
        
        // Prevent negative stock
        if (product.stockQuantity < 0) {
          product.stockQuantity = 0;
        }

        await db.products.put(product);

        // Record stock log
        final log = StockLog()
          ..product.value = product
          ..timestamp = timestamp ?? DateTime.now()
          ..type = type
          ..quantity = quantityChange.abs() // Log absolute value of change
          ..purchasePrice = purchasePrice ?? product.purchasePrice
          ..notes = notes;
        
        await db.stockLogs.put(log);
        await log.product.save();

        // Extra log for out of stock
        if (product.stockQuantity == 0 && quantityChange < 0) {
          final outOfStockLog = StockLog()
            ..product.value = product
            ..timestamp = (timestamp ?? DateTime.now()).add(const Duration(milliseconds: 1))
            ..type = StockLogType.stockOut
            ..quantity = 0
            ..purchasePrice = purchasePrice ?? product.purchasePrice
            ..notes = 'Stok Habis Terjual';
            
          await db.stockLogs.put(outOfStockLog);
          await outOfStockLog.product.save();
        }
      }
    });
  }
  @override
  Future<bool> hasStockUpdates(int productId) async {
    final logs = await db.stockLogs.filter().product((q) => q.idEqualTo(productId)).findAll();
    
    if (logs.length > 1) {
      return true;
    } else if (logs.length == 1) {
      return logs.first.notes != 'Stok Masuk (Kalkulator Porsi)';
    }
    
    return false;
  }

  @override
  Future<List<StockLog>> getStockLogsForProduct(int productId) async {
    return await db.stockLogs.filter().product((q) => q.idEqualTo(productId)).sortByTimestampDesc().findAll();
  }
}
