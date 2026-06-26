import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/database/models/product.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/add_product.dart';
import '../../domain/usecases/update_product.dart';
import '../../domain/usecases/delete_product.dart';
import '../../domain/usecases/update_stock.dart';
import 'stock_state.dart';

class StockCubit extends Cubit<StockState> {
  final GetProducts getProductsUseCase;
  final AddProduct addProductUseCase;
  final UpdateProduct updateProductUseCase;
  final DeleteProduct deleteProductUseCase;
  final UpdateStock updateStockUseCase;

  StockCubit({
    required this.getProductsUseCase,
    required this.addProductUseCase,
    required this.updateProductUseCase,
    required this.deleteProductUseCase,
    required this.updateStockUseCase,
  }) : super(StockInitial());

  Future<void> loadProducts() async {
    try {
      emit(StockLoading());
      final products = await getProductsUseCase();
      emit(StockLoaded(products));
    } catch (e) {
      emit(StockError('Gagal memuat produk: ${e.toString()}'));
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      emit(StockLoading());
      await addProductUseCase(product);
      emit(const StockActionSuccess('Produk berhasil ditambahkan!'));
      await loadProducts(); // Reload list after action
    } catch (e) {
      emit(StockError('Gagal menambah produk: ${e.toString()}'));
      await loadProducts(); // Reload to recover state
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      emit(StockLoading());
      await updateProductUseCase(product);
      emit(const StockActionSuccess('Produk berhasil diperbarui!'));
      await loadProducts();
    } catch (e) {
      emit(StockError('Gagal memperbarui produk: ${e.toString()}'));
      await loadProducts();
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      emit(StockLoading());
      await deleteProductUseCase(id);
      emit(const StockActionSuccess('Produk berhasil dihapus!'));
      await loadProducts();
    } catch (e) {
      emit(StockError('Gagal menghapus produk: ${e.toString()}'));
      await loadProducts();
    }
  }

  Future<void> updateStock({
    required int productId,
    required double quantityChange,
    int? purchasePrice,
    required String type,
    String? notes,
  }) async {
    try {
      emit(StockLoading());
      await updateStockUseCase(
        productId: productId,
        quantityChange: quantityChange,
        purchasePrice: purchasePrice,
        type: type,
        notes: notes,
      );
      emit(const StockActionSuccess('Stok berhasil diperbarui!'));
      await loadProducts();
    } catch (e) {
      emit(StockError('Gagal memperbarui stok: ${e.toString()}'));
      await loadProducts();
    }
  }
}
