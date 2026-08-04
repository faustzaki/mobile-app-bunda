import '../../../../core/database/models/user_profile.dart';

abstract class SettingsRepository {
  Future<UserProfile> getUserProfile();
  Future<void> saveUserProfile(UserProfile profile);
  Future<String> backupData();
  Future<void> restoreData(String filePath);
}
