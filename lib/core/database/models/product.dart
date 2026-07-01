import 'package:isar_community/isar.dart';

part 'product.g.dart';

@collection
class Product {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.hash)
  late String name;

  int purchasePrice = 0;
  int sellingPrice = 0;
  double stockQuantity = 0.0;

  @Index()
  late String unit;

  int? totalModalPrice;
  double? totalModalWeight;
  int? totalPortionPcs;
  int? portionWeight;
  String? notes;

  @Index()
  DateTime? createdAt;

  DateTime? updatedAt;
}
