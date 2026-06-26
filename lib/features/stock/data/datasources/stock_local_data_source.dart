import 'package:isar_community/isar.dart';
import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';

abstract class StockLocalDataSource {
  Future<List<Product>> getProducts();
  Future<Product?> getProductById(int id);
  Future<void> addProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(int id);
  Future<void> updateStock(int productId, double quantityChange, int? purchasePrice, String type, String? notes);
}

class StockLocalDataSourceImpl implements StockLocalDataSource {
  final Isar db;

  StockLocalDataSourceImpl(this.db);

  @override
  Future<List<Product>> getProducts() async {
    return await db.products.where().findAll();
  }

  @override
  Future<Product?> getProductById(int id) async {
    return await db.products.get(id);
  }

  @override
  Future<void> addProduct(Product product) async {
    await db.writeTxn(() async {
      await db.products.put(product);
      
      // Jika produk dibuat langsung dengan stok > 0 (misal dari Kalkulator Porsi)
      if (product.stockQuantity > 0) {
        final log = StockLog()
          ..product.value = product
          ..timestamp = DateTime.now()
          ..type = 'in'
          ..quantity = product.stockQuantity
          ..purchasePrice = product.purchasePrice
          ..notes = 'Stok Awal (Kalkulator Porsi)';
          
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
    String type, 
    String? notes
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
          ..timestamp = DateTime.now()
          ..type = type
          ..quantity = quantityChange.abs() // Log absolute value of change
          ..purchasePrice = purchasePrice ?? product.purchasePrice
          ..notes = notes;
        
        await db.stockLogs.put(log);
        await log.product.save();
      }
    });
  }
}
