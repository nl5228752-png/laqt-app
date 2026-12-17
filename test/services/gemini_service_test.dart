import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:laqt/services/gemini_service.dart';

void main() {
  const testApiKey = 'unit-test-key-not-valid';

  test('sends content to Gemini and parses real response shape', () async {
    final service = GeminiService(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'https://generativelanguage.googleapis.com/v1beta/models/'
          'gemini-2.5-flash:generateContent',
        );
        expect(request.headers['x-goog-api-key'], testApiKey);
        expect(request.url.queryParameters, isEmpty);

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['generationConfig']['responseMimeType'], 'application/json');
        expect(body.toString(), isNot(contains(testApiKey)));
        expect(body.toString(), contains('محتوى تجريبي'));

        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'title': 'عنوان فعلي',
                        'summary': 'هذا ملخص أعاده نموذج Gemini.',
                        'tags': ['تقنية', 'تجربة'],
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      }),
    );

    final result = await service.summarize(
      apiKey: testApiKey,
      contentType: 'note',
      content: 'محتوى تجريبي',
    );

    expect(result.title, 'عنوان فعلي');
    expect(result.summary, 'هذا ملخص أعاده نموذج Gemini.');
    expect(result.tags, ['تقنية', 'تجربة']);
  });

  test('connection test accepts a non-empty Gemini candidate', () async {
    final service = GeminiService(
      client: MockClient((request) async {
        expect(request.headers['x-goog-api-key'], testApiKey);
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'OK'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      }),
    );

    await expectLater(service.testConnection(testApiKey), completes);
  });

  test('invalid API key response is reported without exposing response body', () async {
    final service = GeminiService(
      client: MockClient((request) async {
        return http.Response('sensitive provider response', 401);
      }),
    );

    await expectLater(
      service.testConnection(testApiKey),
      throwsA(
        isA<GeminiException>()
            .having((error) => error.message, 'message', contains('مفتاح Gemini'))
            .having(
              (error) => error.message,
              'message',
              isNot(contains('sensitive provider response')),
            ),
      ),
    );
  });
}
