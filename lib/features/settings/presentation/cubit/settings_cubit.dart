import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository repository;

  SettingsCubit({required this.repository}) : super(SettingsInitial());

  Future<void> loadProfile() async {
    emit(SettingsLoading());
    try {
      final profile = await repository.getUserProfile();
      emit(SettingsLoaded(profile));
    } catch (e) {
      emit(SettingsError('Gagal memuat profil: ${e.toString()}'));
    }
  }

  Future<void> saveProfile(String ownerName, String storeName) async {
    try {
      final profile = await repository.getUserProfile();
      profile.ownerName = ownerName;
      profile.storeName = storeName;
      await repository.saveUserProfile(profile);
      emit(SettingsLoaded(profile));
    } catch (e) {
      emit(SettingsError('Gagal menyimpan profil: ${e.toString()}'));
    }
  }

  Future<void> backupData() async {
    emit(SettingsLoading());
    try {
      final filePath = await repository.backupData();
      emit(SettingsBackupSuccess(filePath));
      loadProfile(); // Reload to get updated lastBackupAt
    } catch (e) {
      emit(SettingsError('Gagal mencadangkan data: ${e.toString()}'));
      loadProfile();
    }
  }

  Future<void> restoreData(String filePath) async {
    emit(SettingsLoading());
    try {
      await repository.restoreData(filePath);
      emit(SettingsRestoreSuccess());
      loadProfile();
    } catch (e) {
      emit(SettingsError('Gagal memulihkan data: ${e.toString()}'));
      loadProfile();
    }
  }
}
