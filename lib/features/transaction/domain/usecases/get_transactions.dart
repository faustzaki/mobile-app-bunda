import '../../../../core/database/models/transaction.dart';
import '../repositories/transaction_repository.dart';

class GetTransactions {
  final TransactionRepository repository;

  GetTransactions(this.repository);

  Future<List<Transaction>> call(DateTime start, DateTime end) async {
    return await repository.getTransactions(start, end);
  }
}
