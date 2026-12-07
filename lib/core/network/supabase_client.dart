import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static bool _isInitialized = false;

  static SupabaseClient? get client {
    if (!_isInitialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    if (url.contains('YOUR_SUPABASE') || anonKey.contains('YOUR_SUPABASE') || !url.startsWith('http')) {
      debugPrint('Supabase credentials are missing or placeholder. App running in local-first mode.');
      return;
    }
    try {
      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
      );
      _isInitialized = true;
    } catch (e) {
      debugPrint('Supabase init skipped/failed: $e');
    }
  }

  static String? get currentUserId {
    try {
      return client?.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  static bool get isAuthenticated => currentUserId != null;
}

