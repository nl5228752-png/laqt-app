import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/network/supabase_client.dart';

class EdgeFunctionService {
  final SupabaseClient? _supabase;

  EdgeFunctionService({SupabaseClient? supabase})
      : _supabase = supabase ?? SupabaseService.client;

  Future<Map<String, dynamic>> processItem({
    required String itemId,
    required String userId,
    required String contentType,
    required String rawContent,
    String? mediaUrl,
  }) async {
    final client = _supabase;
    if (client == null) {
      throw Exception('نظام المعالجة بالذكاء الاصطناعي يتطلب الاتصال بالسحابة');
    }

    final response = await client.functions.invoke(
      'process-item',
      body: {
        'id': itemId,
        'user_id': userId,
        'content_type': contentType,
        'raw_content': rawContent,
        'media_url': mediaUrl,
      },
    );

    if (response.status == 429) {
      throw Exception('QUOTA_EXCEEDED');
    }

    if (response.status != 200) {
      throw Exception(response.data['error'] ?? 'فشل معالجة العنصر بالذكاء الاصطناعي');
    }

    return response.data as Map<String, dynamic>;
  }

  Future<List<double>?> generateQueryEmbedding(String query) async {
    final client = _supabase;
    if (client == null) return null;
    try {
      final response = await client.functions.invoke(
        'generate-embedding',
        body: {'query': query},
      );
      if (response.status == 200 && response.data['embedding'] != null) {
        return List<double>.from(response.data['embedding']);
      }
    } catch (_) {}
    return null;
  }
}
