import '../../../../core/database/models/stock_log.dart';
import '../repositories/stock_repository.dart';

class UpdateStock {
  final StockRepository repository;

  UpdateStock(this.repository);

  Future<void> call({
    required int productId,
    required double quantityChange,
    int? purchasePrice,
    required StockLogType type,
    String? notes,
    DateTime? timestamp,
  }) async {
    await repository.updateStock(
      productId, 
      quantityChange, 
      purchasePrice, 
      type, 
      notes,
      timestamp: timestamp,
    );
  }
}
