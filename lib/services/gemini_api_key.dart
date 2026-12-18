import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class GeminiApiKeyStorage {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> delete();
}

class _FlutterGeminiApiKeyStorage implements GeminiApiKeyStorage {
  const _FlutterGeminiApiKeyStorage(this._storage);

  static const _key = 'gemini_api_key';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);

  @override
  Future<void> delete() => _storage.delete(key: _key);
}

class GeminiApiKey {
  GeminiApiKey({
    required GeminiApiKeyStorage storage,
    String? buildTimeValue,
  }) : _storage = storage,
       _buildTimeValue =
           (buildTimeValue ?? const String.fromEnvironment('GEMINI_API_KEY'))
               .trim();

  static final instance = GeminiApiKey(
    storage: const _FlutterGeminiApiKeyStorage(FlutterSecureStorage()),
  );

  final GeminiApiKeyStorage _storage;
  final String _buildTimeValue;

  bool get hasBuildTimeKey => _buildTimeValue.isNotEmpty;

  Future<String> effectiveKey() async {
    final savedKey = (await _storage.read())?.trim() ?? '';
    return savedKey.isNotEmpty ? savedKey : _buildTimeValue;
  }

  Future<bool> hasSavedKey() async {
    return (await _storage.read())?.trim().isNotEmpty ?? false;
  }

  Future<void> save(String value) async {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(
        value,
        'value',
        'Gemini API key cannot be empty.',
      );
    }
    await _storage.write(normalized);
  }

  Future<void> remove() => _storage.delete();
}
