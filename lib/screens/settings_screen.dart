import 'package:flutter/material.dart';

import '../features/vault/data/datasources/local/app_database.dart';
import '../services/gemini_api_key.dart';
import '../services/gemini_service.dart';
import '../services/google_drive_service.dart';

class SettingsScreen extends StatefulWidget {
  final AppDatabase database;

  const SettingsScreen({super.key, required this.database});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isBusy = true;
  bool _isTestingGemini = false;
  String? _initializationError;

  @override
  void initState() {
    super.initState();
    _initializeDrive();
  }

  Future<void> _initializeDrive() async {
    try {
      await GoogleDriveService.initialize();
    } catch (error) {
      if (mounted) setState(() => _initializationError = error.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _toggleSync(bool enabled) async {
    setState(() => _isBusy = true);
    try {
      final connected = await GoogleDriveService.toggleDriveSync(enabled);
      if (!connected) {
        _showMessage('تم إلغاء تسجيل الدخول؛ بقي النسخ الاحتياطي متوقفاً.');
      } else if (enabled) {
        _showMessage('تم ربط حساب Google. لن تُرفع البيانات إلا عند بدء النسخ يدوياً.');
      }
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _testGeminiConnection() async {
    setState(() => _isTestingGemini = true);
    try {
      if (!GeminiApiKey.isConfigured) {
        throw const GeminiException(
          'لا يوجد مفتاح Gemini في إعدادات بناء هذا التطبيق.',
        );
      }
      await GeminiService().testConnection(GeminiApiKey.value);
      _showMessage('نجح الاتصال بـ Gemini واستقبل التطبيق رد اختبار.');
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isTestingGemini = false);
    }
  }

  Future<void> _disconnectGoogleAccount() async {
    setState(() => _isBusy = true);
    try {
      await GoogleDriveService.disconnectGoogleAccount();
      _showMessage('تم إلغاء ربط حساب Google.');
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _manualBackup() async {
    final passphrase = await _askForPassphrase(
      title: 'تشفير النسخة الاحتياطية',
      description:
          'اكتب عبارة استعادة من 12 حرفاً أو رقماً على الأقل. ستحتاج العبارة نفسها عند الاستعادة، ولا يحفظها التطبيق.',
    );
    if (passphrase == null || !mounted) return;

    setState(() => _isBusy = true);
    try {
      final count = await GoogleDriveService.backupToDrive(
        widget.database,
        passphrase,
      );
      if (mounted) {
        setState(() {});
        _showMessage('اكتمل رفع نسخة مشفّرة تحتوي على $count عنصر.');
      }
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _restoreFromDrive() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('استعادة نسخة Google Drive'),
        content: const Text(
          'ستُدمج عناصر النسخة مع العناصر الموجودة على هذا الجهاز. إذا تطابق معرّف عنصر، ستحل بيانات النسخة مكانه. لن تُحذف العناصر الأخرى.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final passphrase = await _askForPassphrase(
      title: 'عبارة استعادة النسخة',
      description: 'أدخل عبارة الاستعادة التي استخدمتها عند إنشاء النسخة.',
    );
    if (passphrase == null || !mounted) return;

    setState(() => _isBusy = true);
    try {
      final count = await GoogleDriveService.restoreFromDrive(
        widget.database,
        passphrase,
      );
      if (mounted) {
        setState(() {});
        _showMessage('تمت استعادة $count عنصر ودمجه مع التخزين المحلي.');
      }
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<String?> _askForPassphrase({
    required String title,
    required String description,
  }) async {
    final controller = TextEditingController();
    final passphrase = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'عبارة الاستعادة',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().length < 12) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('يجب أن تتكون العبارة من 12 حرفاً أو رقماً على الأقل.'),
                  ),
                );
                return;
              }
              Navigator.pop(context, controller.text);
            },
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
    controller.dispose();
    return passphrase;
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات وإدارة التخزين')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: Colors.green.shade50,
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(Icons.phone_android_rounded, color: Colors.green),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'تُحفظ العناصر أولاً داخل قاعدة SQLite على جهازك. ربط Google Drive اختياري، ولا يبدأ أي رفع تلقائياً.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: Icon(
                GeminiApiKey.isConfigured
                    ? Icons.auto_awesome_rounded
                    : Icons.info_outline_rounded,
                color: GeminiApiKey.isConfigured ? Colors.green : Colors.grey,
              ),
              title: const Text('تحليل Google Gemini'),
              subtitle: Text(
                GeminiApiKey.isConfigured
                    ? 'مفتاح البناء متاح. يُرسل النص عند طلب التحليل فقط.'
                    : 'هذه النسخة لم تُبنَ بمفتاح API. التحليل يبقى غير متاح.',
              ),
              trailing: TextButton(
                onPressed: _isTestingGemini || !GeminiApiKey.isConfigured
                    ? null
                    : _testGeminiConnection,
                child: Text(
                  _isTestingGemini ? 'جارٍ الاختبار...' : 'اختبار الاتصال',
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'نسخة احتياطية مشفّرة على Google Drive',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'يستخدم التطبيق صلاحية مجلد بيانات التطبيق فقط (appDataFolder). عبارة الاستعادة لا تُخزّن؛ احتفظ بها في مكان آمن.',
            style: TextStyle(color: Colors.grey.shade700, height: 1.4),
          ),
          const SizedBox(height: 12),
          if (_initializationError != null)
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'تعذر تهيئة ربط Google: $_initializationError',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  activeColor: primaryColor,
                  secondary: Icon(
                    Icons.cloud_upload_rounded,
                    color: GoogleDriveService.isDriveSyncEnabled
                        ? primaryColor
                        : Colors.grey,
                  ),
                  title: const Text(
                    'السماح بالنسخ الاحتياطي الاختياري',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    GoogleDriveService.isDriveSyncEnabled
                        ? 'مسموح — لا يتم الرفع إلا عند الضغط على زر النسخ'
                        : 'متوقف — بياناتك تبقى محلية',
                  ),
                  value: GoogleDriveService.isDriveSyncEnabled,
                  onChanged: _isBusy ? null : _toggleSync,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.account_circle_rounded),
                  title: const Text('حساب Google'),
                  subtitle: Text(
                    GoogleDriveService.isConnected
                        ? GoogleDriveService.userEmail ?? 'مرتبط'
                        : 'غير مرتبط',
                  ),
                  trailing: GoogleDriveService.isConnected
                      ? TextButton(
                          onPressed:
                              _isBusy ? null : _disconnectGoogleAccount,
                          child: const Text(
                            'إلغاء الربط',
                            style: TextStyle(color: Colors.red),
                          ),
                        )
                      : TextButton(
                          onPressed: _isBusy ? null : () => _toggleSync(true),
                          child: const Text('ربط الحساب'),
                        ),
                ),
                if (GoogleDriveService.lastBackupTime != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.history_rounded, size: 20),
                    title: const Text('آخر نسخة احتياطية ناجحة'),
                    subtitle: Text(
                      '${GoogleDriveService.lastBackupTime!.toLocal()}',
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (GoogleDriveService.isConnected) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isBusy ||
                        !GoogleDriveService.isDriveSyncEnabled
                    ? null
                    : _manualBackup,
                icon: _isBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.cloud_upload_rounded),
                label: Text(
                  _isBusy ? 'جارٍ تنفيذ العملية...' : 'إنشاء نسخة مشفّرة الآن',
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _isBusy ? null : _restoreFromDrive,
                icon: const Icon(Icons.cloud_download_rounded),
                label: const Text('استعادة نسخة ودمجها مع هذا الجهاز'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
