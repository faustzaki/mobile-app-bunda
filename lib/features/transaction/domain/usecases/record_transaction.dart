import '../../../../core/database/models/transaction.dart';
import '../repositories/transaction_repository.dart';

class RecordTransaction {
  final TransactionRepository repository;

  RecordTransaction(this.repository);

  Future<void> call(Transaction transaction) async {
    // 1. Calculate totalAmount and totalProfit if not already done
    int totalAmount = 0;
    int totalProfit = 0;
    
    for (var item in transaction.items) {
      final itemTotal = (item.sellingPrice ?? 0) * (item.quantity ?? 1).toInt();
      final itemProfit = itemTotal - ((item.purchasePrice ?? 0) * (item.quantity ?? 1).toInt());
      
      item.subtotalAmount = itemTotal;
      item.subtotalProfit = itemProfit;
      
      totalAmount += itemTotal;
      totalProfit += itemProfit;
    }
    
    transaction.totalAmount = totalAmount;
    transaction.totalProfit = totalProfit;
    
    // 2. Assign timestamp to current time for recording
    transaction.timestamp = DateTime.now();
    
    // 3. Save
    await repository.saveTransaction(transaction);
  }
}
