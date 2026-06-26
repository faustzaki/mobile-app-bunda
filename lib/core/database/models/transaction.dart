import 'package:isar_community/isar.dart';

part 'transaction.g.dart';

@collection
class Transaction {
  Id id = Isar.autoIncrement;

  @Index()
  late DateTime timestamp;

  int totalAmount = 0;
  int totalProfit = 0;

  List<TransactionItem> items = [];
}

@embedded
class TransactionItem {
  int? productId;
  String? productName;
  double? quantity;
  int? purchasePrice;
  int? sellingPrice;
  int? subtotalAmount;
  int? subtotalProfit;
}
