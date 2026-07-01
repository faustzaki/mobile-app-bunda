import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';

abstract class StockRepository {
  Future<List<Product>> getProducts({DateTime? date});
  Future<Product?> getProductById(int id);
  Future<void> addProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(int id);
  Future<void> updateStock(int productId, double quantityChange, int? purchasePrice, StockLogType type, String? notes, {DateTime? timestamp});
  Future<bool> hasStockUpdates(int productId);
  Future<List<StockLog>> getStockLogsForProduct(int productId);
}
