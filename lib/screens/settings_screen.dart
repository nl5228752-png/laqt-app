import 'package:flutter/material.dart';
import '../models/saved_item.dart';
import '../services/google_drive_service.dart';

class SettingsScreen extends StatefulWidget {
  final List<SavedItem> currentItems;

  const SettingsScreen({super.key, required this.currentItems});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isSyncing = false;

  void _toggleSync(bool value) async {
    if (value) {
      final success = await GoogleDriveService.connectGoogleAccount();
      if (mounted && success) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم ربط حساب جوجل وتفعيل النسخ الاحتياطي السحابي بنجاح ☁️')),
        );
      }
    } else {
      await GoogleDriveService.toggleDriveSync(false);
      setState(() {});
    }
  }

  void _manualBackup() async {
    setState(() => _isSyncing = true);
    try {
      final count = await GoogleDriveService.backupToDrive(widget.currentItems);
      if (mounted) {
        setState(() => _isSyncing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم حفظ نسخة احتياطية لـ $count عنصر على Google Drive ☁️'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSyncing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات وإدارة التخزين'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Local Storage Card Info
            Card(
              elevation: 0,
              color: Colors.green.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.green.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: const Icon(Icons.phone_android_rounded, color: Colors.green),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'التخزين المحفوظ محلياً (Offline-First)',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'جميع المحفوظات والملخصات مخزنة بأمان داخل جوالك بدون سيرفرات خارجية أو تسجيل دخول إجباري.',
                            style: TextStyle(color: Colors.green.shade900, fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Google Drive Backup Section
            const Text(
              'النسخ الاحتياطي السحابي (Google Drive):',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'ربط حساب جوجل هو خيار اختياري تماماً للنسخ الاحتياطي وحفظ بياناتك السحابية الخاصة عند تغيير هاتفك المحمول.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 16),

            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: primaryColor,
                    secondary: Icon(
                      Icons.cloud_upload_rounded,
                      color: GoogleDriveService.isDriveSyncEnabled ? primaryColor : Colors.grey,
                    ),
                    title: const Text('تفعيل النسخ الاحتياطي السحابي على Google Drive', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    subtitle: Text(
                      GoogleDriveService.isDriveSyncEnabled
                          ? 'مفعّل تلقائياً وحفظ النسخ الاحتياطية سحابياً'
                          : 'معطّل (البيانات محفوظة على الجوال فقط)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: GoogleDriveService.isDriveSyncEnabled,
                    onChanged: _toggleSync,
                  ),
                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(Icons.account_circle_rounded),
                    title: const Text('حساب جوجل المرتبط'),
                    subtitle: Text(
                      GoogleDriveService.isConnected
                          ? GoogleDriveService.userEmail ?? 'تم الربط'
                          : 'غير مرتبط (اضغط للربط الاختياري)',
                      style: TextStyle(color: GoogleDriveService.isConnected ? Colors.green : Colors.grey),
                    ),
                    trailing: GoogleDriveService.isConnected
                        ? TextButton(
                            onPressed: () async {
                              await GoogleDriveService.disconnectGoogleAccount();
                              setState(() {});
                            },
                            child: const Text('إلغاء الربط', style: TextStyle(color: Colors.red)),
                          )
                        : TextButton(
                            onPressed: () => _toggleSync(true),
                            child: const Text('ربط الحساب'),
                          ),
                  ),

                  if (GoogleDriveService.lastBackupTime != null) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.history_rounded, size: 20),
                      title: const Text('آخر نسخة احتياطية ناجحة', style: TextStyle(fontSize: 13)),
                      subtitle: Text(
                        '${GoogleDriveService.lastBackupTime!.year}/${GoogleDriveService.lastBackupTime!.month}/${GoogleDriveService.lastBackupTime!.day} - ${GoogleDriveService.lastBackupTime!.hour}:${GoogleDriveService.lastBackupTime!.minute}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons
            if (GoogleDriveService.isConnected) ...[
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSyncing ? null : _manualBackup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: _isSyncing
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.cloud_sync_rounded),
                  label: Text(
                    _isSyncing ? 'جاري النسخ الاحتياطي السحابي...' : 'إنشاء نسخة احتياطية الآن على Google Drive ☁️',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
