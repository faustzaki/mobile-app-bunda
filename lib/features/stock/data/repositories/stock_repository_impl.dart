import '../../../../core/database/models/product.dart';
import '../../domain/repositories/stock_repository.dart';
import '../datasources/stock_local_data_source.dart';

class StockRepositoryImpl implements StockRepository {
  final StockLocalDataSource localDataSource;

  StockRepositoryImpl(this.localDataSource);

  @override
  Future<List<Product>> getProducts() async {
    return await localDataSource.getProducts();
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
    String type, 
    String? notes
  ) async {
    await localDataSource.updateStock(productId, quantityChange, purchasePrice, type, notes);
  }
}
