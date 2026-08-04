import '../../../../core/database/models/user_profile.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  SettingsRepositoryImpl(this.localDataSource);

  @override
  Future<UserProfile> getUserProfile() {
    return localDataSource.getUserProfile();
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) {
    return localDataSource.saveUserProfile(profile);
  }

  @override
  Future<String> backupData() {
    return localDataSource.exportBackupJson();
  }

  @override
  Future<void> restoreData(String filePath) {
    return localDataSource.importBackupJson(filePath);
  }
}
