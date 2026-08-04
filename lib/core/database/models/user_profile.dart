import 'package:isar_community/isar.dart';

part 'user_profile.g.dart';

@collection
class UserProfile {
  Id id = 1; // Singleton profile

  String ownerName = 'Bunda';
  String storeName = 'Warung Sayur Bunda';

  DateTime? lastBackupAt;
  DateTime? createdAt;
  DateTime? updatedAt;
}
