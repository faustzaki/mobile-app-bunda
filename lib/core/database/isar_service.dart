import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'database_seeder.dart';
import 'models/product.dart';
import 'models/stock_log.dart';
import 'models/transaction.dart';
import 'models/chat_message.dart';

class IsarService {
  late Future<Isar> db;

  IsarService() {
    db = openDB();
  }

  Future<Isar> openDB() async {
    final dir = await getApplicationDocumentsDirectory();
    
    if (Isar.instanceNames.isEmpty) {
      final isar = await Isar.open(
        [
          ProductSchema,
          StockLogSchema,
          TransactionSchema,
          ChatMessageSchema,
        ],
        directory: dir.path,
        inspector: true,
      );
      
      // Auto-detect & wipe old dummy data
      final hasDummy = await isar.products.filter().nameEqualTo('Bayam Ikat').findFirst();
      if (hasDummy != null) {
        await isar.writeTxn(() async {
          await isar.clear();
        });
        await DatabaseSeeder.seed(isar);
      }

      return isar;
    }
    
    return Future.value(Isar.getInstance());
  }

  Future<void> clearAllData() async {
    final isar = await db;
    await DatabaseSeeder.clearData(isar);
  }
}
