import 'package:isar_community/isar.dart';
import '../../../../core/database/models/transaction.dart';
import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';

abstract class TransactionLocalDataSource {
  Future<List<Transaction>> getTransactions(DateTime start, DateTime end);
  Future<void> saveTransaction(Transaction transaction);
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final Isar db;

  TransactionLocalDataSourceImpl(this.db);

  @override
  Future<List<Transaction>> getTransactions(DateTime start, DateTime end) async {
    return await db.transactions
        .where()
        .timestampBetween(start, end)
        .sortByTimestampDesc()
        .findAll();
  }

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    await db.writeTxn(() async {
      // 1. Save the transaction itself
      await db.transactions.put(transaction);

      // 2. Process each item to deduct stock and record stock log
      for (final item in transaction.items) {
        if (item.productId != null) {
          final product = await db.products.get(item.productId!);
          if (product != null) {
            // Deduct stock
            product.stockQuantity -= (item.quantity ?? 0);
            
            // Per feedback, allow negative stock?
            // "stok 0 tidak akan menjadi negatif melainkan dipangkas ke 0"
            if (product.stockQuantity < 0) {
              product.stockQuantity = 0;
            }

            await db.products.put(product);

            // Record stock log
            final log = StockLog()
              ..product.value = product
              ..timestamp = DateTime.now()
              ..type = StockLogType.sale
              ..quantity = (item.quantity ?? 0).toDouble()
              ..purchasePrice = product.purchasePrice
              ..notes = 'Terjual';
              
            await db.stockLogs.put(log);
            await log.product.save();

            // Extra log for out of stock
            if (product.stockQuantity == 0) {
              final outOfStockLog = StockLog()
                ..product.value = product
                ..timestamp = DateTime.now().add(const Duration(milliseconds: 1))
                ..type = StockLogType.stockOut
                ..quantity = 0
                ..purchasePrice = product.purchasePrice
                ..notes = 'Stok Habis Terjual';
                
              await db.stockLogs.put(outOfStockLog);
              await outOfStockLog.product.save();
            }
          }
        }
      }
    });
  }
}
