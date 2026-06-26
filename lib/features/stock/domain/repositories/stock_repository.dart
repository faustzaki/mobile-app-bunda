import '../../../../core/database/models/product.dart';

abstract class StockRepository {
  Future<List<Product>> getProducts();
  Future<Product?> getProductById(int id);
  Future<void> addProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(int id);
  Future<void> updateStock(int productId, double quantityChange, int? purchasePrice, String type, String? notes);
}
