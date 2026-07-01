import '../../../../core/database/models/product.dart';
import '../repositories/stock_repository.dart';

class GetProducts {
  final StockRepository repository;

  GetProducts(this.repository);

  Future<List<Product>> call({DateTime? date}) async {
    return await repository.getProducts(date: date);
  }
}
