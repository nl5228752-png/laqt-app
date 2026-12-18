import 'package:flutter_test/flutter_test.dart';
import 'package:laqt/services/gemini_api_key.dart';

class _MemoryGeminiApiKeyStorage implements GeminiApiKeyStorage {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async {
    this.value = value;
  }

  @override
  Future<void> delete() async {
    value = null;
  }
}

void main() {
  test('saved key takes precedence over build-time key', () async {
    final storage = _MemoryGeminiApiKeyStorage()..value = 'saved-key';
    final apiKey = GeminiApiKey(
      storage: storage,
      buildTimeValue: 'build-time-key',
    );

    expect(await apiKey.effectiveKey(), 'saved-key');
  });

  test('removing saved key falls back to build-time key', () async {
    final storage = _MemoryGeminiApiKeyStorage()..value = 'saved-key';
    final apiKey = GeminiApiKey(
      storage: storage,
      buildTimeValue: 'build-time-key',
    );

    await apiKey.remove();

    expect(await apiKey.effectiveKey(), 'build-time-key');
  });

  test('saved key is trimmed before storing', () async {
    final storage = _MemoryGeminiApiKeyStorage();
    final apiKey = GeminiApiKey(storage: storage, buildTimeValue: '');

    await apiKey.save('  user-key  ');

    expect(storage.value, 'user-key');
    expect(await apiKey.effectiveKey(), 'user-key');
  });

  test('returns an empty key when no source is configured', () async {
    final apiKey = GeminiApiKey(
      storage: _MemoryGeminiApiKeyStorage(),
      buildTimeValue: '',
    );

    expect(await apiKey.effectiveKey(), isEmpty);
    expect(apiKey.hasBuildTimeKey, isFalse);
  });
}
