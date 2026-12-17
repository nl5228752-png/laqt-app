import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/vault/data/datasources/local/app_database.dart';
import 'drive_backup_crypto.dart';

class DriveBackupException implements Exception {
  final String message;

  const DriveBackupException(this.message);

  @override
  String toString() => message;
}

class GoogleDriveService {
  static const _driveAppDataScope =
      'https://www.googleapis.com/auth/drive.appdata';
  static const _backupFileName = 'laqt-sqlite-backup.enc';
  static const _enabledKey = 'google_drive_backup_enabled';
  static const _lastBackupKey = 'google_drive_last_backup';

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [_driveAppDataScope],
  );
  static final http.Client _httpClient = http.Client();

  static bool isDriveSyncEnabled = false;
  static bool isConnected = false;
  static String? userEmail;
  static DateTime? lastBackupTime;
  static GoogleSignInAccount? _account;
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    final preferences = await SharedPreferences.getInstance();
    isDriveSyncEnabled = preferences.getBool(_enabledKey) ?? false;
    final lastBackup = preferences.getString(_lastBackupKey);
    lastBackupTime = lastBackup == null ? null : DateTime.tryParse(lastBackup);

    if (isDriveSyncEnabled) {
      try {
        _account = await _googleSignIn.signInSilently();
        _updateConnectionState(_account);
      } on PlatformException catch (error) {
        throw DriveBackupException(_authErrorMessage(error));
      }
    }
    _initialized = true;
  }

  static Future<bool> connectGoogleAccount() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return false;
      _account = account;
      _updateConnectionState(account);
      await account.authentication;
      return true;
    } on PlatformException catch (error) {
      throw DriveBackupException(_authErrorMessage(error));
    } catch (error) {
      throw DriveBackupException('تعذر تسجيل الدخول إلى Google: $error');
    }
  }

  static Future<void> disconnectGoogleAccount() async {
    try {
      await _googleSignIn.signOut();
      _account = null;
      _updateConnectionState(null);
      await toggleDriveSync(false);
    } on PlatformException catch (error) {
      throw DriveBackupException(_authErrorMessage(error));
    }
  }

  static Future<bool> toggleDriveSync(bool enable) async {
    await initialize();
    if (enable && !isConnected) {
      final connected = await connectGoogleAccount();
      if (!connected) return false;
    }

    isDriveSyncEnabled = enable;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, enable);
    return true;
  }

  static Future<int> backupToDrive(
    AppDatabase database,
    String passphrase,
  ) async {
    _requireReadyForBackup();
    final temporaryFile = await _temporaryDatabaseFile();
    try {
      await database.exportToFile(temporaryFile);
      final encrypted = await DriveBackupCrypto.encrypt(
        await temporaryFile.readAsBytes(),
        passphrase,
      );
      final token = await _accessToken();
      final existingBackups = await _listBackups(token);
      final existingId =
          existingBackups.isNotEmpty ? existingBackups.first['id'] : null;
      final uploaded = await _uploadBackup(
        token,
        encrypted,
        existingId is String ? existingId : null,
      );
      final uploadedId = uploaded['id'];
      if (uploadedId is! String || uploadedId.isEmpty) {
        throw const DriveBackupException(
          'لم يُرجع Google Drive معرّف النسخة المرفوعة.',
        );
      }

      lastBackupTime = DateTime.now();
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _lastBackupKey,
        lastBackupTime!.toIso8601String(),
      );
      return await database.countItems();
    } on DriveBackupException {
      rethrow;
    } on SocketException {
      throw const DriveBackupException(
        'تعذر الاتصال بالإنترنت. تحقق من اتصالك ثم حاول مجدداً.',
      );
    } on http.ClientException {
      throw const DriveBackupException(
        'تعذر الاتصال بخدمة Google Drive. تحقق من اتصالك بالإنترنت.',
      );
    } on TimeoutException {
      throw const DriveBackupException(
        'انتهت مهلة الاتصال بـ Google Drive. حاول مرة أخرى.',
      );
    } on FormatException catch (error) {
      throw DriveBackupException(error.message);
    } catch (error) {
      throw DriveBackupException('فشل إنشاء النسخة الاحتياطية: $error');
    } finally {
      if (await temporaryFile.exists()) await temporaryFile.delete();
    }
  }

  static Future<int> restoreFromDrive(
    AppDatabase database,
    String passphrase,
  ) async {
    if (!isConnected) {
      throw const DriveBackupException('اربط حساب Google أولاً لاستعادة النسخة.');
    }

    final temporaryFile = await _temporaryDatabaseFile();
    try {
      final token = await _accessToken();
      final backups = await _listBackups(token);
      if (backups.isEmpty) {
        throw const DriveBackupException(
          'لا توجد نسخة احتياطية في مجلد بيانات التطبيق بحساب Google هذا.',
        );
      }

      final fileId = backups.first['id'];
      if (fileId is! String || fileId.isEmpty) {
        throw const DriveBackupException(
          'تعذر قراءة ملف النسخة الاحتياطية من Google Drive.',
        );
      }

      final encrypted = await _downloadBackup(token, fileId);
      final sqliteBytes = await DriveBackupCrypto.decrypt(
        encrypted,
        passphrase,
      );
      await temporaryFile.writeAsBytes(sqliteBytes, flush: true);
      return await database.restoreFromFile(temporaryFile);
    } on DriveBackupException {
      rethrow;
    } on SocketException {
      throw const DriveBackupException(
        'تعذر الاتصال بالإنترنت. تحقق من اتصالك ثم حاول مجدداً.',
      );
    } on http.ClientException {
      throw const DriveBackupException(
        'تعذر الاتصال بخدمة Google Drive. تحقق من اتصالك بالإنترنت.',
      );
    } on TimeoutException {
      throw const DriveBackupException(
        'انتهت مهلة الاتصال بـ Google Drive. حاول مرة أخرى.',
      );
    } on FormatException catch (error) {
      throw DriveBackupException(error.message);
    } catch (error) {
      throw DriveBackupException('فشلت استعادة النسخة الاحتياطية: $error');
    } finally {
      if (await temporaryFile.exists()) await temporaryFile.delete();
    }
  }

  static Future<String> _accessToken() async {
    final account = _account;
    if (account == null) {
      throw const DriveBackupException(
        'انتهت جلسة Google. أعد ربط حسابك ثم حاول مجدداً.',
      );
    }

    final authentication = await account.authentication;
    final token = authentication.accessToken;
    if (token == null || token.isEmpty) {
      throw const DriveBackupException(
        'لم يتمكن Google من إصدار رمز وصول. أعد تسجيل الدخول.',
      );
    }
    return token;
  }

  static Future<List<Map<String, dynamic>>> _listBackups(String token) async {
    final uri = Uri.https('www.googleapis.com', '/drive/v3/files', {
      'q':
          "name = '$_backupFileName' and 'appDataFolder' in parents and trashed = false",
      'spaces': 'appDataFolder',
      'fields': 'files(id,name,modifiedTime)',
      'orderBy': 'modifiedTime desc',
      'pageSize': '100',
    });
    final response = await _httpClient.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 30));
    final body = _decodeResponse(response);
    final files = body['files'];
    if (files == null) return [];
    if (files is! List || files.any((file) => file is! Map)) {
      throw const DriveBackupException(
        'أعاد Google Drive قائمة نسخ احتياطية بصيغة غير متوقعة.',
      );
    }
    return files
        .map((file) => Map<String, dynamic>.from(file as Map))
        .toList(growable: false);
  }

  static Future<Map<String, dynamic>> _uploadBackup(
    String token,
    List<int> encrypted,
    String? existingFileId,
  ) async {
    final boundary = 'laqt-${DateTime.now().microsecondsSinceEpoch}';
    final metadata = jsonEncode({
      'name': _backupFileName,
      if (existingFileId == null) 'parents': ['appDataFolder'],
    });
    final start = utf8.encode(
      '--$boundary\r\n'
      'Content-Type: application/json; charset=UTF-8\r\n\r\n'
      '$metadata\r\n'
      '--$boundary\r\n'
      'Content-Type: application/octet-stream\r\n\r\n',
    );
    final end = utf8.encode('\r\n--$boundary--');
    final bytes = Uint8List.fromList([...start, ...encrypted, ...end]);
    final uri = Uri.https(
      'www.googleapis.com',
      existingFileId == null
          ? '/upload/drive/v3/files'
          : '/upload/drive/v3/files/$existingFileId',
      {
        'uploadType': 'multipart',
        'fields': 'id,name,modifiedTime',
      },
    );
    final request = http.Request(
      existingFileId == null ? 'POST' : 'PATCH',
      uri,
    )
      ..headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type': 'multipart/related; boundary=$boundary',
      })
      ..bodyBytes = bytes;
    final streamedResponse = await _httpClient
        .send(request)
        .timeout(const Duration(seconds: 60));
    final response = await http.Response.fromStream(streamedResponse)
        .timeout(const Duration(seconds: 60));
    return _decodeResponse(response);
  }

  static Future<List<int>> _downloadBackup(String token, String fileId) async {
    final uri = Uri.https('www.googleapis.com', '/drive/v3/files/$fileId', {
      'alt': 'media',
    });
    final response = await _httpClient.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 60));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwHttpError(response.statusCode, response.body);
    }
    return response.bodyBytes;
  }

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwHttpError(response.statusCode, response.body);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const DriveBackupException(
        'أعاد Google Drive استجابة غير متوقعة.',
      );
    }
    return decoded;
  }

  static Never _throwHttpError(int statusCode, String body) {
    if (statusCode == 401) {
      throw const DriveBackupException(
        'انتهت صلاحية جلسة Google. أعد ربط حسابك.',
      );
    }
    if (statusCode == 403) {
      throw const DriveBackupException(
        'رفض Google Drive الطلب. تحقق من تفعيل Drive API وصلاحية appDataFolder في إعدادات OAuth.',
      );
    }
    if (statusCode == 404) {
      throw const DriveBackupException('لم يعد ملف النسخة موجوداً في Drive.');
    }
    if (statusCode == 429 || statusCode >= 500) {
      throw const DriveBackupException(
        'خدمة Google Drive مشغولة مؤقتاً. حاول مرة أخرى لاحقاً.',
      );
    }
    throw DriveBackupException(
      'رفض Google Drive الطلب (HTTP $statusCode): $body',
    );
  }

  static Future<File> _temporaryDatabaseFile() async {
    final directory = await getTemporaryDirectory();
    return File(
      '${directory.path}/laqt_backup_${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
  }

  static void _requireReadyForBackup() {
    if (!isConnected) {
      throw const DriveBackupException('اربط حساب Google أولاً.');
    }
    if (!isDriveSyncEnabled) {
      throw const DriveBackupException(
        'فعّل النسخ الاحتياطي الاختياري أولاً.',
      );
    }
  }

  static void _updateConnectionState(GoogleSignInAccount? account) {
    _account = account;
    isConnected = account != null;
    userEmail = account?.email;
  }

  static String _authErrorMessage(PlatformException error) {
    if (error.code == 'sign_in_canceled') {
      return 'تم إلغاء تسجيل الدخول إلى Google.';
    }
    return 'تعذر تسجيل الدخول إلى Google: ${error.message ?? error.code}';
  }
}
