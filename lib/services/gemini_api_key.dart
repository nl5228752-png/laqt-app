class GeminiApiKey {
  static const value = String.fromEnvironment('GEMINI_API_KEY');
  static bool get isConfigured => value.trim().isNotEmpty;
}
