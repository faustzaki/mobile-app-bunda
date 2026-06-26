import '../../../../core/database/models/transaction.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> getTransactions(DateTime start, DateTime end);
  Future<void> saveTransaction(Transaction transaction);
}
