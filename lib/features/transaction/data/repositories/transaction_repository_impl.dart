import '../../../../core/database/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_data_source.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<List<Transaction>> getTransactions(DateTime start, DateTime end) async {
    return await localDataSource.getTransactions(start, end);
  }

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    await localDataSource.saveTransaction(transaction);
  }
}
