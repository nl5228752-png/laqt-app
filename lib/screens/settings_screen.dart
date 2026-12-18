import 'package:flutter/material.dart';

import '../services/gemini_api_key.dart';
import '../services/gemini_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  bool _isTestingGemini = false;
  bool _isSavingGeminiKey = false;
  bool _isRemovingGeminiKey = false;
  bool _isLoadingKeyStatus = true;
  bool _isApiKeyVisible = false;
  bool _hasSavedGeminiKey = false;
  String? _keyStorageError;

  bool get _isGeminiBusy =>
      _isTestingGemini ||
      _isSavingGeminiKey ||
      _isRemovingGeminiKey ||
      _isLoadingKeyStatus;

  @override
  void initState() {
    super.initState();
    _loadKeyStatus();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadKeyStatus() async {
    try {
      final hasSavedKey = await GeminiApiKey.instance.hasSavedKey();
      if (mounted) setState(() => _hasSavedGeminiKey = hasSavedKey);
    } catch (error) {
      if (mounted) {
        setState(() => _keyStorageError = 'تعذر قراءة المفتاح المحفوظ: $error');
      }
    } finally {
      if (mounted) setState(() => _isLoadingKeyStatus = false);
    }
  }

  Future<void> _saveGeminiKey() async {
    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      _showMessage('أدخل مفتاح Gemini قبل الحفظ.', isError: true);
      return;
    }

    setState(() => _isSavingGeminiKey = true);
    try {
      await GeminiApiKey.instance.save(apiKey);
      if (!mounted) return;
      setState(() {
        _hasSavedGeminiKey = true;
        _keyStorageError = null;
        _apiKeyController.clear();
      });
      _showMessage('تم حفظ مفتاح Gemini على هذا الجهاز.');
    } catch (error) {
      _showMessage('تعذر حفظ مفتاح Gemini: $error', isError: true);
    } finally {
      if (mounted) setState(() => _isSavingGeminiKey = false);
    }
  }

  Future<void> _removeGeminiKey() async {
    setState(() => _isRemovingGeminiKey = true);
    try {
      await GeminiApiKey.instance.remove();
      if (!mounted) return;
      setState(() {
        _hasSavedGeminiKey = false;
        _keyStorageError = null;
        _apiKeyController.clear();
      });
      _showMessage(
        GeminiApiKey.instance.hasBuildTimeKey
            ? 'تم حذف المفتاح المحفوظ. سيُستخدم مفتاح البناء إن كان متاحاً.'
            : 'تم حذف مفتاح Gemini المحفوظ.',
      );
    } catch (error) {
      _showMessage('تعذر حذف مفتاح Gemini: $error', isError: true);
    } finally {
      if (mounted) setState(() => _isRemovingGeminiKey = false);
    }
  }

  Future<void> _testGeminiConnection() async {
    setState(() => _isTestingGemini = true);
    try {
      final enteredKey = _apiKeyController.text.trim();
      final apiKey = enteredKey.isNotEmpty
          ? enteredKey
          : await GeminiApiKey.instance.effectiveKey();
      if (apiKey.isEmpty) {
        throw const GeminiException(
          'أدخل مفتاح Gemini أو احفظه من هذه الصفحة أولاً.',
        );
      }
      await GeminiService().testConnection(apiKey);
      _showMessage('نجح الاتصال بـ Gemini واستقبل التطبيق رد اختبار.');
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isTestingGemini = false);
    }
  }

  String get _keyStatus {
    if (_isLoadingKeyStatus) return 'جارٍ التحقق من إعداد المفتاح...';
    if (_keyStorageError != null) return _keyStorageError!;
    if (_hasSavedGeminiKey) return 'يوجد مفتاح محفوظ بأمان على هذا الجهاز.';
    if (GeminiApiKey.instance.hasBuildTimeKey) {
      return 'لا يوجد مفتاح محفوظ؛ سيُستخدم مفتاح البناء إن توفر.';
    }
    return 'لا يوجد مفتاح. أضف مفتاح Google AI Studio لتفعيل التحليل.';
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
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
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
                      'تُحفظ العناصر داخل قاعدة SQLite على جهازك وتبقى متاحة دون اتصال بالإنترنت.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تحليل Google Gemini',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _keyStatus,
                    style: TextStyle(
                      color: _keyStorageError == null
                          ? Colors.grey.shade700
                          : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: !_isApiKeyVisible,
                    autocorrect: false,
                    enableSuggestions: false,
                    enabled: !_isSavingGeminiKey && !_isRemovingGeminiKey,
                    decoration: InputDecoration(
                      labelText: 'مفتاح Gemini API',
                      hintText: 'الصق مفتاح Google AI Studio',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _isApiKeyVisible
                            ? 'إخفاء المفتاح'
                            : 'إظهار المفتاح',
                        onPressed: () {
                          setState(() => _isApiKeyVisible = !_isApiKeyVisible);
                        },
                        icon: Icon(
                          _isApiKeyVisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _isGeminiBusy ? null : _saveGeminiKey,
                        icon: _isSavingGeminiKey
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _isSavingGeminiKey ? 'جارٍ الحفظ...' : 'حفظ المفتاح',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isGeminiBusy ? null : _testGeminiConnection,
                        icon: _isTestingGemini
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.wifi_tethering),
                        label: Text(
                          _isTestingGemini ? 'جارٍ الاختبار...' : 'اختبار الاتصال',
                        ),
                      ),
                      if (_hasSavedGeminiKey)
                        TextButton.icon(
                          onPressed: _isGeminiBusy ? null : _removeGeminiKey,
                          icon: _isRemovingGeminiKey
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.delete_outline),
                          label: Text(
                            _isRemovingGeminiKey
                                ? 'جارٍ الحذف...'
                                : 'حذف المفتاح المحفوظ',
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'يُحفظ المفتاح على هذا الجهاز ولا يُنقل مع النسخ الاحتياطية. يُرسل إلى Gemini عند طلب التحليل فقط، ويمكن استخراجه من التطبيق أثناء استخدامه.',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
