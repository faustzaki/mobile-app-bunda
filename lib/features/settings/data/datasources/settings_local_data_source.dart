import 'dart:convert';
import 'dart:io';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/database/isar_service.dart';
import '../../../../core/database/models/user_profile.dart';
import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';
import '../../../../core/database/models/transaction.dart';
import '../../../../core/database/models/chat_message.dart';

abstract class SettingsLocalDataSource {
  Future<UserProfile> getUserProfile();
  Future<void> saveUserProfile(UserProfile profile);
  Future<String> exportBackupJson();
  Future<void> importBackupJson(String filePath);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final IsarService isarService;

  SettingsLocalDataSourceImpl(this.isarService);

  @override
  Future<UserProfile> getUserProfile() async {
    final isar = await isarService.db;
    final profile = await isar.userProfiles.get(1);
    if (profile == null) {
      final defaultProfile = UserProfile();
      await isar.writeTxn(() async {
        await isar.userProfiles.put(defaultProfile);
      });
      return defaultProfile;
    }
    return profile;
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    final isar = await isarService.db;
    profile.id = 1;
    profile.updatedAt = DateTime.now();
    await isar.writeTxn(() async {
      await isar.userProfiles.put(profile);
    });
  }

  @override
  Future<String> exportBackupJson() async {
    final isar = await isarService.db;
    
    // Export all collections to JSON
    final products = await isar.products.where().exportJson();
    final stockLogs = await isar.stockLogs.where().exportJson();
    final transactions = await isar.transactions.where().exportJson();
    final chatMessages = await isar.chatMessages.where().exportJson();
    final userProfiles = await isar.userProfiles.where().exportJson();

    final Map<String, dynamic> backupData = {
      'version': 1,
      'exportDate': DateTime.now().toIso8601String(),
      'products': products,
      'stockLogs': stockLogs,
      'transactions': transactions,
      'chatMessages': chatMessages,
      'userProfiles': userProfiles,
    };

    final jsonString = jsonEncode(backupData);
    
    // Get temporary directory for share
    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '${dir.path}/BundaPlus_Backup_$timestamp.json';
    
    final file = File(filePath);
    await file.writeAsString(jsonString);
    
    // Update lastBackupAt
    final profile = await getUserProfile();
    profile.lastBackupAt = DateTime.now();
    await saveUserProfile(profile);

    return filePath;
  }

  @override
  Future<void> importBackupJson(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('File backup tidak ditemukan.');
    }

    final jsonString = await file.readAsString();
    final Map<String, dynamic> backupData = jsonDecode(jsonString);

    if (backupData['version'] != 1 || backupData['products'] == null) {
      throw Exception('Format file backup tidak valid.');
    }

    final isar = await isarService.db;

    await isar.writeTxn(() async {
      // Clear existing data
      await isar.clear();

      // Import products
      final productsList = (backupData['products'] as List).cast<Map<String, dynamic>>();
      await isar.products.importJson(productsList);

      // Import stock logs
      final stockLogsList = (backupData['stockLogs'] as List).cast<Map<String, dynamic>>();
      await isar.stockLogs.importJson(stockLogsList);

      // Import transactions
      final transactionsList = (backupData['transactions'] as List).cast<Map<String, dynamic>>();
      await isar.transactions.importJson(transactionsList);

      // Import chat messages
      final chatMessagesList = (backupData['chatMessages'] as List).cast<Map<String, dynamic>>();
      await isar.chatMessages.importJson(chatMessagesList);

      // Import user profiles
      final userProfilesList = (backupData['userProfiles'] as List).cast<Map<String, dynamic>>();
      await isar.userProfiles.importJson(userProfilesList);
    });
  }
}
