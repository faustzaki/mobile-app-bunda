import '../../../../core/database/models/product.dart';
import '../repositories/stock_repository.dart';

class UpdateProduct {
  final StockRepository repository;

  UpdateProduct(this.repository);

  Future<void> call(Product product) async {
    await repository.updateProduct(product);
  }
}
