import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/database/models/transaction.dart';
import '../../../../core/database/models/product.dart';
import '../../domain/usecases/get_transactions.dart';
import '../../domain/usecases/record_transaction.dart';
import 'transaction_state.dart';

class TransactionCubit extends Cubit<TransactionState> {
  final GetTransactions getTransactionsUseCase;
  final RecordTransaction recordTransactionUseCase;

  // Active cart for kasir
  final List<TransactionItem> _cartItems = [];

  TransactionCubit({
    required this.getTransactionsUseCase,
    required this.recordTransactionUseCase,
  }) : super(TransactionInitial());

  // Cart operations
  void addProductToCart(Product product, {double quantity = 1.0}) {
    if (product.stockQuantity <= 0) return;

    // Check if product already in cart
    final existingIndex = _cartItems.indexWhere((item) => item.productId == product.id);
    
    if (existingIndex >= 0) {
      final newQty = (_cartItems[existingIndex].quantity ?? 0) + quantity;
      if (newQty <= product.stockQuantity) {
        _cartItems[existingIndex].quantity = newQty;
      } else {
        _cartItems[existingIndex].quantity = product.stockQuantity;
      }
    } else {
      final item = TransactionItem()
        ..productId = product.id
        ..productName = product.name
        ..purchasePrice = product.purchasePrice
        ..sellingPrice = product.sellingPrice
        ..quantity = quantity;
        
      _cartItems.add(item);
    }
    
    _emitCartUpdated();
  }
  
  void removeProductFromCart(int productId) {
    _cartItems.removeWhere((item) => item.productId == productId);
    _emitCartUpdated();
  }

  void updateItemQuantity(int productId, double quantity) {
    final index = _cartItems.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index].quantity = quantity;
      }
      _emitCartUpdated();
    }
  }

  void clearCart() {
    _cartItems.clear();
    _emitCartUpdated();
  }

  void _emitCartUpdated() {
    int total = 0;
    for (var item in _cartItems) {
      total += (item.sellingPrice ?? 0) * (item.quantity ?? 1).toInt();
    }
    emit(TransactionCartUpdated(List.from(_cartItems), total));
  }

  Future<void> checkout() async {
    if (_cartItems.isEmpty) return;

    try {
      emit(TransactionLoading());
      
      final transaction = Transaction()
        ..items = List.from(_cartItems);
        
      await recordTransactionUseCase(transaction);
      
      _cartItems.clear();
      emit(TransactionSuccess('Penjualan berhasil dicatat!'));
      _emitCartUpdated();
    } catch (e) {
      emit(TransactionError('Gagal mencatat penjualan: ${e.toString()}'));
      _emitCartUpdated(); // Recover cart state
    }
  }

  Future<void> recordQuickSoldOut(Product product) async {
    if (product.stockQuantity <= 0) return;

    try {
      emit(TransactionLoading());
      
      final item = TransactionItem()
        ..productId = product.id
        ..productName = product.name
        ..purchasePrice = product.purchasePrice
        ..sellingPrice = product.sellingPrice
        ..quantity = product.stockQuantity;
        
      final transaction = Transaction()
        ..items = [item];
        
      await recordTransactionUseCase(transaction);
      
      emit(TransactionSuccess('Sisa stok "${product.name}" berhasil dicatat sebagai terjual habis!'));
    } catch (e) {
      emit(TransactionError('Gagal mencatat terjual habis: ${e.toString()}'));
    }
  }

  Future<void> loadTransactions(DateTime start, DateTime end) async {
    try {
      emit(TransactionLoading());
      final transactions = await getTransactionsUseCase(start, end);
      emit(TransactionLoaded(transactions));
    } catch (e) {
      emit(TransactionError('Gagal memuat histori penjualan: ${e.toString()}'));
    }
  }
}
