import 'package:isar_community/isar.dart';

class DatabaseSeeder {
  static Future<void> seed(Isar isar) async {
    // Dummy seeder has been removed.
    // Return early so no random data is injected into production database.
    return;
  }

  static Future<void> clearData(Isar isar) async {
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }
}
