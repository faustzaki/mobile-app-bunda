import '../repositories/stock_repository.dart';

class UpdateStock {
  final StockRepository repository;

  UpdateStock(this.repository);

  Future<void> call({
    required int productId,
    required double quantityChange,
    int? purchasePrice,
    required String type,
    String? notes,
  }) async {
    await repository.updateStock(
      productId, 
      quantityChange, 
      purchasePrice, 
      type, 
      notes
    );
  }
}
