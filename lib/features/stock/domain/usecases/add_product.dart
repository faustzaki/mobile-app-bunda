import '../../../../core/database/models/product.dart';
import '../repositories/stock_repository.dart';

class AddProduct {
  final StockRepository repository;

  AddProduct(this.repository);

  Future<void> call(Product product) async {
    await repository.addProduct(product);
  }
}
