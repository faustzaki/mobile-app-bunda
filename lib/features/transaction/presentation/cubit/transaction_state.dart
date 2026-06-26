import 'package:equatable/equatable.dart';
import '../../../../core/database/models/transaction.dart';

abstract class TransactionState {}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;

  TransactionLoaded(this.transactions);
}

class TransactionError extends TransactionState {
  final String message;

  TransactionError(this.message);
}

// State for active cart (kasir)
class TransactionCartUpdated extends TransactionState {
  final List<TransactionItem> items;
  final int totalAmount;
  
  TransactionCartUpdated(this.items, this.totalAmount);
}

class TransactionSuccess extends TransactionState {
  final String message;

  TransactionSuccess(this.message);
}
