import '../repositories/stock_repository.dart';

class CheckStockUpdates {
  final StockRepository repository;

  CheckStockUpdates(this.repository);

  Future<bool> call(int productId) async {
    return await repository.hasStockUpdates(productId);
  }
}
