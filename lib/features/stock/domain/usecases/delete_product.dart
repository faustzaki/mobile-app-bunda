import '../repositories/stock_repository.dart';

class DeleteProduct {
  final StockRepository repository;

  DeleteProduct(this.repository);

  Future<void> call(int id) async {
    await repository.deleteProduct(id);
  }
}
