import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class GeminiException implements Exception {
  final String message;

  const GeminiException(this.message);

  @override
  String toString() => message;
}

class GeminiAnalysis {
  final String title;
  final String summary;
  final List<String> tags;

  const GeminiAnalysis({
    required this.title,
    required this.summary,
    required this.tags,
  });
}

class GeminiService {
  static const model = 'gemini-2.5-flash';
  static const _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent';
  static final http.Client _defaultClient = http.Client();

  final http.Client _client;

  GeminiService({http.Client? client}) : _client = client ?? _defaultClient;

  Future<GeminiAnalysis> summarize({
    required String apiKey,
    required String contentType,
    required String content,
    String? title,
  }) async {
    final prompt = '''
أنت مساعد داخل تطبيق حفظ شخصي. حلّل المحتوى المقدم فقط، ولا تدّع قراءة صفحة أو فيديو من رابط وحده.
أعد JSON فقط بالشكل التالي:
{"title":"عنوان عربي موجز","summary":"ملخص أمين ومختصر باللغة العربية","tags":["وسم1","وسم2"]}
استخدم من 3 إلى 6 وسوم قصيرة. إذا كان المدخل رابطاً بلا نص الصفحة، اذكر في الملخص أن محتوى الرابط لم يُرفق ولا تخمّن محتواه.
نوع المحتوى: $contentType
العنوان الحالي: ${title?.trim().isNotEmpty == true ? title : 'غير محدد'}
المحتوى:
$content
''';
    final response = await _generate(
      apiKey: apiKey,
      prompt: prompt,
      responseMimeType: 'application/json',
      timeout: const Duration(seconds: 45),
    );

    try {
      final decoded = jsonDecode(response);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException();
      }
      final summary = decoded['summary'];
      final returnedTitle = decoded['title'];
      final rawTags = decoded['tags'];
      if (summary is! String ||
          summary.trim().isEmpty ||
          rawTags is! List) {
        throw const FormatException();
      }
      final tags = rawTags
          .whereType<String>()
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .take(8)
          .toList(growable: false);
      if (tags.isEmpty) throw const FormatException();
      return GeminiAnalysis(
        title: returnedTitle is String && returnedTitle.trim().isNotEmpty
            ? returnedTitle.trim()
            : (title ?? '').trim(),
        summary: summary.trim(),
        tags: tags,
      );
    } on FormatException {
      throw const GeminiException(
        'وصل رد Gemini، لكن تعذر قراءة الملخص والوسوم. حاول مرة أخرى.',
      );
    }
  }

  Future<void> testConnection(String apiKey) async {
    final response = await _generate(
      apiKey: apiKey,
      prompt: 'Reply with exactly: OK',
      timeout: const Duration(seconds: 20),
    );
    if (response.trim().isEmpty) {
      throw const GeminiException('اتصلنا بـ Gemini لكن لم يصل رد نصي.');
    }
  }

  Future<String> _generate({
    required String apiKey,
    required String prompt,
    String? responseMimeType,
    required Duration timeout,
  }) async {
    if (apiKey.trim().isEmpty) {
      throw const GeminiException(
        'مفتاح Gemini غير محفوظ. أضفه من الإعدادات أولاً.',
      );
    }

    try {
      final request = http.Request('POST', Uri.parse(_endpoint))
        ..followRedirects = false
        ..headers.addAll({
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey.trim(),
        })
        ..body = jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt},
              ],
            },
          ],
          if (responseMimeType != null)
            'generationConfig': {
              'responseMimeType': responseMimeType,
            },
        });
      final streamedResponse = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse)
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _httpError(response.statusCode);
      }

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const GeminiException('أعاد Gemini استجابة غير متوقعة.');
      }
      final candidates = body['candidates'];
      if (candidates is! List || candidates.isEmpty) {
        throw const GeminiException(
          'لم يُرجع Gemini نتيجة. قد يكون المحتوى محظوراً أو غير مدعوم.',
        );
      }
      final firstCandidate = candidates.first;
      if (firstCandidate is! Map<String, dynamic>) {
        throw const GeminiException('أعاد Gemini نتيجة بصيغة غير متوقعة.');
      }
      final content = firstCandidate['content'];
      final parts = content is Map<String, dynamic> ? content['parts'] : null;
      if (parts is! List) {
        throw const GeminiException('لم يصل نص من Gemini.');
      }
      final text = parts
          .whereType<Map<String, dynamic>>()
          .map((part) => part['text'])
          .whereType<String>()
          .join();
      if (text.trim().isEmpty) {
        throw const GeminiException('لم يصل نص من Gemini.');
      }
      return text;
    } on GeminiException {
      rethrow;
    } on SocketException {
      throw const GeminiException(
        'تعذر الاتصال بالإنترنت. تحقق من اتصالك ثم حاول مجدداً.',
      );
    } on http.ClientException {
      throw const GeminiException(
        'تعذر الاتصال بخدمة Gemini. تحقق من الشبكة وحاول مجدداً.',
      );
    } on TimeoutException {
      throw const GeminiException('انتهت مهلة الاتصال بـ Gemini. حاول مجدداً.');
    } on FormatException {
      throw const GeminiException('أعاد Gemini بيانات غير صالحة.');
    } catch (error) {
      throw GeminiException('فشل طلب Gemini: $error');
    }
  }

  GeminiException _httpError(int statusCode) {
    if (statusCode == 400 || statusCode == 401) {
      return const GeminiException(
        'رفض Gemini الطلب. تحقق من صحة مفتاح API وإعداداته في Google AI Studio.',
      );
    }
    if (statusCode == 403) {
      return const GeminiException(
        'مفتاح Gemini غير مخوّل لهذا الطلب أو لا تتوفر له صلاحية استخدام النموذج.',
      );
    }
    if (statusCode == 404) {
      return const GeminiException(
        'نموذج Gemini المحدد غير متاح لهذا المفتاح أو في منطقتك.',
      );
    }
    if (statusCode == 429) {
      return const GeminiException(
        'تم تجاوز حصة Gemini أو حد الطلبات. تحقق من الحصة في Google AI Studio.',
      );
    }
    if (statusCode >= 500) {
      return const GeminiException(
        'خدمة Gemini غير متاحة مؤقتاً. حاول مرة أخرى لاحقاً.',
      );
    }
    return GeminiException('رفض Gemini الطلب (HTTP $statusCode).');
  }
}
