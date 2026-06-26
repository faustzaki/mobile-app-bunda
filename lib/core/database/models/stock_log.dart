import 'package:isar_community/isar.dart';
import 'product.dart';

part 'stock_log.g.dart';

@collection
class StockLog {
  Id id = Isar.autoIncrement;

  final product = IsarLink<Product>();

  @Index()
  late DateTime timestamp;

  late String type;
  
  double quantity = 0.0;
  
  int? purchasePrice;
  String? notes;
}
