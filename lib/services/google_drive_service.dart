import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/saved_item.dart';

class GoogleDriveService {
  static bool isDriveSyncEnabled = false;
  static bool isConnected = false;
  static String? userEmail;
  static DateTime? lastBackupTime;

  static Future<bool> connectGoogleAccount() async {
    // Simulates Google Sign-In & Drive AppData API permission authorization
    await Future.delayed(const Duration(milliseconds: 800));
    isConnected = true;
    userEmail = 'user.example@gmail.com';
    isDriveSyncEnabled = true;
    return true;
  }

  static Future<void> disconnectGoogleAccount() async {
    await Future.delayed(const Duration(milliseconds: 300));
    isConnected = false;
    userEmail = null;
    isDriveSyncEnabled = false;
  }

  static Future<bool> toggleDriveSync(bool enable) async {
    if (enable && !isConnected) {
      return await connectGoogleAccount();
    } else {
      isDriveSyncEnabled = enable;
      return true;
    }
  }

  static Future<int> backupToDrive(List<SavedItem> items) async {
    if (!isConnected || !isDriveSyncEnabled) {
      throw Exception('يرجى ربط حساب جوجل وتفعيل النسخ الاحتياطي أولاً');
    }

    // Convert items to JSON payload for Google Drive AppData folder backup
    final jsonList = items.map((item) => {
      'id': item.id,
      'title': item.title,
      'rawContent': item.rawContent,
      'summary': item.summary,
      'contentType': item.contentType,
      'autoTags': item.autoTags,
      'createdAt': item.createdAt.toIso8601String(),
      'isSynced': true,
    }).toList();

    final payload = jsonEncode({'version': 1, 'items': jsonList});
    debugPrint('Google Drive Backup Payload Size: ${payload.length} bytes');

    await Future.delayed(const Duration(milliseconds: 1200));
    lastBackupTime = DateTime.now();
    return items.length;
  }

  static Future<List<SavedItem>> restoreFromDrive() async {
    if (!isConnected) {
      throw Exception('يرجى ربط حساب جوجل أولاً');
    }

    await Future.delayed(const Duration(milliseconds: 1500));
    return [];
  }
}
