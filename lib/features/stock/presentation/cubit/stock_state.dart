import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';

abstract class StockState {
  const StockState();
}

class StockInitial extends StockState {}

class StockLoading extends StockState {}

class StockLoaded extends StockState {
  final List<Product> products;

  const StockLoaded(this.products);
}

class StockError extends StockState {
  final String message;

  StockError(this.message);
}

class StockLogsLoading extends StockState {}

class StockLogsLoaded extends StockState {
  final List<StockLog> logs;

  StockLogsLoaded(this.logs);
}

class StockLogsError extends StockState {
  final String message;

  StockLogsError(this.message);
}

// State used specifically for form submissions (add/update)
class StockActionSuccess extends StockState {
  final String message;
  
  const StockActionSuccess(this.message);
}
