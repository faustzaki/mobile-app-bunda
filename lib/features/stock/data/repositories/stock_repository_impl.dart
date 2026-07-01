import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';
import '../../domain/repositories/stock_repository.dart';
import '../datasources/stock_local_data_source.dart';

class StockRepositoryImpl implements StockRepository {
  final StockLocalDataSource localDataSource;

  StockRepositoryImpl(this.localDataSource);

  @override
  Future<List<Product>> getProducts({DateTime? date}) async {
    return await localDataSource.getProducts(date: date);
  }

  @override
  Future<Product?> getProductById(int id) async {
    return await localDataSource.getProductById(id);
  }

  @override
  Future<void> addProduct(Product product) async {
    await localDataSource.addProduct(product);
  }

  @override
  Future<void> updateProduct(Product product) async {
    await localDataSource.updateProduct(product);
  }

  @override
  Future<void> deleteProduct(int id) async {
    await localDataSource.deleteProduct(id);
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
    await localDataSource.updateStock(productId, quantityChange, purchasePrice, type, notes, timestamp: timestamp);
  }

  @override
  Future<bool> hasStockUpdates(int productId) async {
    return await localDataSource.hasStockUpdates(productId);
  }

  @override
  Future<List<StockLog>> getStockLogsForProduct(int productId) async {
    return await localDataSource.getStockLogsForProduct(productId);
  }
}
