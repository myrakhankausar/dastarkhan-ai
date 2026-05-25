import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AIRecognitionService {
  static const double _minimumConfidence = 0.42;
  static const double _clueConfidence = 0.24;

  AIRecognitionService({http.Client? client})
      : _client = client ?? http.Client();

  static const String _model = 'gemini-1.5-flash';
  final http.Client _client;

  String get _geminiApiKey => dotenv.env['GEMINI_API_KEY']?.trim() ?? '';
  bool get isConfigured =>
      _geminiApiKey.isNotEmpty && _geminiApiKey != 'your_api_key_here';

  Future<RecognitionResult> recognizeIngredients(
    Uint8List bytes, {
    required String mimeType,
  }) async {
    debugPrint(
      'GEMINI_REQUEST bytes=${bytes.lengthInBytes} mime=$mimeType configured=$isConfigured',
    );

    if (!isConfigured) {
      return const RecognitionResult(
        ingredients: [],
        confidence: 0,
        message:
            'AI recognition is not configured. Add GEMINI_API_KEY to .env.',
        status: RecognitionStatus.notConfigured,
      );
    }

    try {
      final response = await _client.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_geminiApiKey',
        ),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': _visionPrompt},
                {
                  'inlineData': {
                    'mimeType': mimeType,
                    'data': base64Encode(bytes),
                  },
                },
              ],
            },
          ],
          'generationConfig': {
            'temperature': 0,
            'responseMimeType': 'application/json',
          },
        }),
      );

      debugPrint('GEMINI_STATUS: ${response.statusCode}');
      debugPrint('GEMINI_BODY: ${response.body}');

      if (response.statusCode != 200) {
        return RecognitionResult(
          ingredients: [],
          confidence: 0,
          message:
              'AI request failed with status ${response.statusCode}. Check API key, quota, or request payload.',
          status: RecognitionStatus.failed,
        );
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = payload['candidates'] as List<dynamic>? ?? const [];
      if (candidates.isEmpty) {
        return const RecognitionResult(
          ingredients: [],
          confidence: 0,
          message: 'No ingredients found.',
          status: RecognitionStatus.empty,
        );
      }

      final candidate = candidates.first as Map<String, dynamic>;
      final content = candidate['content'] as Map<String, dynamic>? ?? const {};
      final parts = content['parts'] as List<dynamic>? ?? const [];
      if (parts.isEmpty) {
        return const RecognitionResult(
          ingredients: [],
          confidence: 0,
          message: 'AI returned no content for this image.',
          status: RecognitionStatus.empty,
        );
      }

      final text =
          (parts.first as Map<String, dynamic>)['text']?.toString() ?? '';
      debugPrint('GEMINI_RAW_TEXT: $text');

      final decoded = _extractJsonObject(text);
      if (decoded == null) {
        return const RecognitionResult(
          ingredients: [],
          confidence: 0,
          message: 'AI response was not valid JSON.',
          status: RecognitionStatus.failed,
        );
      }
      final extracted = _extractIngredients(decoded);
      var ingredients = extracted
          .where((item) => item.confidence >= _minimumConfidence)
          .map((item) => item.name)
          .toList(growable: false);
      ingredients = _promotePlovClues(extracted, ingredients);
      final averageConfidence = extracted.isEmpty
          ? 0.0
          : extracted.map((item) => item.confidence).reduce((a, b) => a + b) /
              extracted.length;

      debugPrint('GEMINI_INGREDIENTS: $ingredients');

      if (ingredients.isEmpty) {
        return RecognitionResult(
          ingredients: [],
          confidence: 0,
          message: extracted.isEmpty
              ? 'No food ingredients were confidently recognized in the image.'
              : 'Food items were detected but still too uncertain to use.',
          status: RecognitionStatus.empty,
        );
      }

      return RecognitionResult(
        ingredients: ingredients,
        confidence: averageConfidence.clamp(0.0, 1.0).toDouble(),
        message: null,
        status: RecognitionStatus.success,
      );
    } catch (e, stackTrace) {
      debugPrint('GEMINI_ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);
      return const RecognitionResult(
        ingredients: [],
        confidence: 0,
        message: 'Unexpected AI analysis error.',
        status: RecognitionStatus.failed,
      );
    }
  }

  Map<String, dynamic>? _extractJsonObject(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      final match = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (match == null) return null;
      final extracted = match.group(0);
      if (extracted == null) return null;
      try {
        final decoded = jsonDecode(extracted);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  List<_DetectedIngredient> _extractIngredients(Map<String, dynamic> decoded) {
    final byName = <String, double>{};
    final rawItems = decoded['ingredients'] as List<dynamic>? ?? const [];

    for (final item in rawItems) {
      final parsed = _parseIngredient(item);
      if (parsed == null) continue;
      final canonical = _canonicalIngredient(parsed.name);
      final previous = byName[canonical] ?? 0;
      if (parsed.confidence > previous) {
        byName[canonical] = parsed.confidence;
      }
    }

    final results = byName.entries
        .map((entry) => _DetectedIngredient(entry.key, entry.value))
        .toList(growable: false)
      ..sort((a, b) => b.confidence.compareTo(a.confidence));
    return results;
  }

  _DetectedIngredient? _parseIngredient(dynamic item) {
    if (item is String) {
      final cleaned = item.trim().toLowerCase();
      if (cleaned.isEmpty) return null;
      return _DetectedIngredient(cleaned, 0.8);
    }

    if (item is Map<String, dynamic>) {
      final rawName = (item['name'] ?? item['ingredient'] ?? '').toString();
      final name = rawName.trim().toLowerCase();
      if (name.isEmpty) return null;

      final confidenceValue = item['confidence'];
      final confidence = confidenceValue is num
          ? confidenceValue.toDouble()
          : double.tryParse(confidenceValue?.toString() ?? '') ?? 0.0;

      return _DetectedIngredient(
        name,
        confidence.clamp(0.0, 1.0).toDouble(),
      );
    }

    return null;
  }

  List<String> _promotePlovClues(
    List<_DetectedIngredient> extracted,
    List<String> accepted,
  ) {
    final current = accepted.toSet();
    final clueMap = <String, double>{};
    for (final item in extracted) {
      clueMap[item.name] = item.confidence;
    }

    final hasRice = (clueMap['rice'] ?? 0) >= _clueConfidence;
    final hasMeat = (clueMap['meat'] ?? 0) >= _clueConfidence;
    final hasCarrot = (clueMap['carrot'] ?? 0) >= _clueConfidence;

    if (hasRice && hasMeat && hasCarrot) {
      current
        ..add('rice')
        ..add('meat')
        ..add('carrot');
    }

    return current.toList(growable: false);
  }

  String _canonicalIngredient(String value) {
    final cleaned = value.trim().toLowerCase();
    if (cleaned.contains('beef') ||
        cleaned.contains('lamb') ||
        cleaned.contains('pork') ||
        cleaned.contains('raw meat') ||
        cleaned == 'meat') {
      return 'meat';
    }
    if (cleaned.contains('carrot')) {
      return 'carrot';
    }
    if (cleaned.contains('rice')) {
      return 'rice';
    }
    return cleaned;
  }
}

const String _visionPrompt = '''
Analyze this food image carefully.
This can be a collage or multi-object ingredient photo.
Identify every directly visible food ingredient aggressively, especially when several separate foods appear in one image.
Focus on food objects only and ignore background, plate edges, tablecloth, shadows, and empty space.
Support single-ingredient photos and multi-ingredient collage photos.
Common ingredients include grains, rice, raw meat, beef, lamb, carrots, onions, potatoes, fruit, vegetables, herbs, and dairy.
Prefer generic ingredient names when needed, for example use "meat" for raw beef/lamb pieces if the exact type is unclear.
If rice, raw meat, and carrot are all visible anywhere in the collage, include all three.
Do not require perfect certainty before listing a visible food ingredient.
Do not guess hidden ingredients, cookware, or unrelated finished dishes.
If the photo only shows one orange, return only orange.
If the photo only shows potatoes, return only potato.
If the photo shows rice, meat, and carrot, return all three.
Return strict JSON only in this format:
{
  "ingredients": [
    { "name": "orange", "confidence": 0.98 },
    { "name": "banana", "confidence": 0.72 }
  ]
}
Use lowercase English ingredient names and confidence values from 0 to 1.
''';

enum RecognitionStatus { success, empty, failed, notConfigured }

class RecognitionResult {
  const RecognitionResult({
    required this.ingredients,
    required this.confidence,
    required this.status,
    this.message,
  });

  final List<String> ingredients;
  final double confidence;
  final String? message;
  final RecognitionStatus status;

  bool get isSuccess => status == RecognitionStatus.success;
}

class _DetectedIngredient {
  const _DetectedIngredient(this.name, this.confidence);

  final String name;
  final double confidence;
}
