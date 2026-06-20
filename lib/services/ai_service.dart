import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

// Not metnini yapay zeka ile düzenler/iyileştirir.

class AiService {
  static const String apiKey = ''; // boşsa DEMO modu
  static const String model = 'claude-haiku-4-5-20251001';

  bool get isConfigured => apiKey.isNotEmpty;

  Future<String> improveNote(String title, String content) async {
    final prompt =
        'Aşağıdaki notu daha düzenli, akıcı ve anlaşılır hale getir. '
        'Yalnızca düzenlenmiş not metnini döndür, başka açıklama ekleme.\n\n'
        'Başlık: $title\n\nNot:\n$content';

    if (apiKey.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 600));
      final base = content.trim().isEmpty ? title.trim() : content.trim();
      return base.isEmpty
          ? '(Demo) AI önerisi için AiService içine API anahtarı ekleyin.'
          : '$base\n\n— (Demo AI) Gerçek öneri için API anahtarı ekleyin.';
    }

    try {
      final client = HttpClient();
      final request = await client.postUrl(
        Uri.parse('https://api.anthropic.com/v1/messages'),
      );
      request.headers.set('content-type', 'application/json');
      request.headers.set('x-api-key', apiKey);
      request.headers.set('anthropic-version', '2023-06-01');
      request.write(jsonEncode({
        'model': model,
        'max_tokens': 600,
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
      }));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode != 200) {
        debugPrint('AI error ${response.statusCode}: $body');
        return content;
      }
      final data = jsonDecode(body) as Map<String, dynamic>;
      final blocks = (data['content'] as List?) ?? const [];
      final text = blocks
          .where((b) => b is Map && b['type'] == 'text')
          .map((b) => b['text'] as String)
          .join('\n')
          .trim();
      return text.isEmpty ? content : text;
    } catch (e) {
      debugPrint('AI exception: $e');
      return content;
    }
  }
}
