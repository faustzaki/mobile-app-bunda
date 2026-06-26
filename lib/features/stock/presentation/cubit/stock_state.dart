import '../../../../core/database/models/product.dart';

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

  const StockError(this.message);
}

// State used specifically for form submissions (add/update)
class StockActionSuccess extends StockState {
  final String message;
  
  const StockActionSuccess(this.message);
}
