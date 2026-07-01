import '../../../../core/database/models/stock_log.dart';
import '../repositories/stock_repository.dart';

class GetStockLogs {
  final StockRepository repository;

  GetStockLogs(this.repository);

  Future<List<StockLog>> call(int productId) async {
    return await repository.getStockLogsForProduct(productId);
  }
}
