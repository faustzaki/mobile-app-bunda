import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'database_seeder.dart';
import 'models/product.dart';
import 'models/stock_log.dart';
import 'models/transaction.dart';
import 'models/chat_message.dart';
import 'models/user_profile.dart';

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
          UserProfileSchema,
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

      // Ensure default user profile exists
      final profileCount = await isar.userProfiles.count();
      if (profileCount == 0) {
        await isar.writeTxn(() async {
          await isar.userProfiles.put(UserProfile());
        });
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
