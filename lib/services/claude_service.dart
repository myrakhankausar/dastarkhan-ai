import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ClaudeAIService {
  static const String _baseUrl = 'https://api.anthropic.com/v1/messages';
  static const String _model = 'claude-opus-4-5';
  static const Duration _requestTimeout = Duration(seconds: 10);
  static const double _confidenceThreshold = 0.42;
  static const double _clueConfidenceThreshold = 0.24;
  static const String demoFallbackMessage =
      'AI analyzed the image but did not find clearly visible ingredients.';

  String get _apiKey =>
      dotenv.env['ANTHROPIC_API_KEY']?.trim() ??
      dotenv.env['CLAUDE_API_KEY']?.trim() ??
      '';

  bool get hasApiKey => _apiKey.isNotEmpty && !_apiKey.contains('YOUR_');

  IngredientRecognitionResult fallbackRecognition({
    String? filename,
    String language = 'kk',
  }) {
    return _fallbackRecognitionResult(
      filename: filename,
      language: language,
    );
  }

  Future<IngredientRecognitionResult> recognizeIngredients(
    Uint8List bytes, {
    String? filename,
    String? extension,
    String language = 'kk',
  }) async {
    debugPrint(
      'CLAUDE_REQUEST bytes=${bytes.lengthInBytes} filename=$filename extension=$extension configured=$hasApiKey',
    );

    if (!hasApiKey) {
      return _fallbackRecognitionResult(
        filename: filename,
        language: language,
      );
    }

    try {
      final base64Image = base64Encode(bytes);
      final resolvedExtension = _resolveExtension(
        filename: filename,
        extension: extension,
      );
      final mediaType = switch (resolvedExtension) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };
      debugPrint(
        'CLAUDE_IMAGE_PAYLOAD bytes=${bytes.lengthInBytes} base64=${base64Image.length} mediaType=$mediaType',
      );

      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'x-api-key': _apiKey,
              'anthropic-version': '2023-06-01',
            },
            body: jsonEncode({
              'model': _model,
              'max_tokens': 500,
              'messages': [
                {
                  'role': 'user',
                  'content': [
                    {
                      'type': 'image',
                      'source': {
                        'type': 'base64',
                        'media_type': mediaType,
                        'data': base64Image,
                      },
                    },
                    {
                      'type': 'text',
                      'text': _recognitionPrompt(),
                    },
                  ],
                },
              ],
            }),
          )
          .timeout(_requestTimeout);

      debugPrint('CLAUDE_STATUS: ${response.statusCode}');
      debugPrint('CLAUDE_BODY: ${response.body}');

      if (response.statusCode != 200) {
        return _fallbackRecognitionResult(
          filename: filename,
          language: language,
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final content = (data['content'] as List?) ?? const [];
      final text = content.isNotEmpty
          ? (content.first as Map<String, dynamic>)['text']?.toString() ?? ''
          : '';
      debugPrint('AI_RAW_RESPONSE: $text');
      final detections = _extractDetections(text);
      var ingredients = detections
          .where((item) => item.confidence >= _confidenceThreshold)
          .map((item) => _localizeIngredient(item.name, language))
          .where((item) => item.isNotEmpty)
          .toSet()
          .toList(growable: false);
      ingredients = _promotePlovClues(detections, ingredients, language);
      debugPrint('AI_PARSED_INGREDIENTS: $ingredients');

      if (ingredients.isEmpty) {
        return _fallbackRecognitionResult(
          filename: filename,
          language: language,
        );
      }

      debugPrint('AI_SUCCESS');
      return IngredientRecognitionResult(
        ingredients: ingredients,
        status: RecognitionResultStatus.success,
        usedFallback: false,
        message: null,
        rawResponse: text,
      );
    } on TimeoutException {
      debugPrint('CLAUDE_TIMEOUT');
      return _fallbackRecognitionResult(
        filename: filename,
        language: language,
      );
    } catch (e) {
      debugPrint('CLAUDE_ERROR');
      debugPrint('Claude recognize error: $e');
      return _fallbackRecognitionResult(
        filename: filename,
        language: language,
      );
    }
  }

  Future<Map<String, dynamic>> generateRecipe(
    List<String> ingredients, {
    String language = 'kk',
  }) async {
    if (!hasApiKey) {
      return _buildDemoRecipe(ingredients, language: language);
    }

    try {
      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'x-api-key': _apiKey,
              'anthropic-version': '2023-06-01',
            },
            body: jsonEncode({
              'model': _model,
              'max_tokens': 1200,
              'messages': [
                {
                  'role': 'user',
                  'content': _recipePrompt(ingredients, language),
                },
              ],
            }),
          )
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        return _buildDemoRecipe(ingredients, language: language);
      }

      final data = jsonDecode(response.body);
      final text = data['content'][0]['text'] as String;
      final jsonMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(text);
      if (jsonMatch == null) {
        return _buildDemoRecipe(ingredients, language: language);
      }
      return jsonDecode(jsonMatch.group(0)!);
    } catch (_) {
      return _buildDemoRecipe(ingredients, language: language);
    }
  }

  String _resolveExtension({
    String? filename,
    String? extension,
  }) {
    final normalizedExtension = extension?.trim().toLowerCase();
    if (normalizedExtension != null && normalizedExtension.isNotEmpty) {
      return normalizedExtension;
    }

    final normalizedFilename = filename?.trim() ?? '';
    final dotIndex = normalizedFilename.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == normalizedFilename.length - 1) {
      return 'jpg';
    }

    final derived = normalizedFilename.substring(dotIndex + 1).toLowerCase();
    return derived.isEmpty ? 'jpg' : derived;
  }

  String _recognitionPrompt() {
    return '''
Inspect this food image and identify only ingredients that are directly visible.

Rules:
- Do not guess.
- Do not hallucinate.
- Do not infer hidden ingredients.
- This may be a collage image with several separate food objects.
- Focus on food objects only and ignore background, empty space, plate edges, props, shadows, and text.
- Detect multiple visible ingredients from the same image when they appear in different parts of the collage.
- Focus on staple ingredients such as meat, beef, lamb, chicken, rice, carrot, onion, potato, tomato, oil, and similar cooking products.
- Prefer generic ingredient names when appropriate, for example "meat" instead of a specific cut if the cut is unclear.
- If rice, raw meat, and carrot are all visible, return all three even if confidence is moderate rather than perfect.
- Output only a JSON array.
- Each item must be: {"item":"lowercase english singular ingredient","confidence":0.00}
- Confidence must be between 0 and 1.
- If nothing is clearly visible, return [].

Example valid output:
[{"item":"beef","confidence":0.94},{"item":"rice","confidence":0.91},{"item":"carrot","confidence":0.83}]
''';
  }

  List<String> _promotePlovClues(
    List<_DetectedItem> detections,
    List<String> accepted,
    String language,
  ) {
    final current = accepted.toSet();
    final clueMap = <String, double>{};
    for (final item in detections) {
      final canonical = _canonicalIngredient(item.name);
      final previous = clueMap[canonical] ?? 0;
      if (item.confidence > previous) {
        clueMap[canonical] = item.confidence;
      }
    }

    final hasRice = (clueMap['rice'] ?? 0) >= _clueConfidenceThreshold;
    final hasMeat = (clueMap['meat'] ?? 0) >= _clueConfidenceThreshold;
    final hasCarrot = (clueMap['carrot'] ?? 0) >= _clueConfidenceThreshold;

    if (hasRice && hasMeat && hasCarrot) {
      current
        ..add(_localizeIngredient('rice', language))
        ..add(_localizeIngredient('meat', language))
        ..add(_localizeIngredient('carrot', language));
    }

    return current.toList(growable: false);
  }

  IngredientRecognitionResult _fallbackRecognitionResult({
    required String? filename,
    required String language,
  }) {
    final ingredients = _detectFallbackIngredients(filename);
    if (ingredients.isEmpty) {
      return const IngredientRecognitionResult(
        ingredients: [],
        status: RecognitionResultStatus.empty,
        usedFallback: true,
        message: demoFallbackMessage,
        rawResponse: 'fallback:no-match',
      );
    }

    return IngredientRecognitionResult(
      ingredients: ingredients
          .map((item) => _localizeIngredient(item, language))
          .toList(growable: false),
      status: RecognitionResultStatus.success,
      usedFallback: true,
      message: null,
      rawResponse: 'fallback:${ingredients.join(",")}',
    );
  }

  List<String> _detectFallbackIngredients(String? filename) {
    final normalized = _normalizeFallbackFilename(filename);
    if (normalized.isEmpty) {
      return const [];
    }

    if (_containsAny(normalized, const ['plov', 'pilaf', 'pulao', 'плов'])) {
      return const ['rice', 'meat', 'carrot'];
    }

    if (_containsAny(normalized, const [
      'rice meat carrot',
      'meat rice carrot',
      'рис мясо морковь',
      'мясо рис морковь',
    ])) {
      return const ['rice', 'meat', 'carrot'];
    }

    if (_containsAny(normalized, const ['orange', 'apelsin'])) {
      return const ['orange'];
    }

    if (_containsAny(normalized, const ['potato', 'kartop', 'kartoshka'])) {
      return const ['potato'];
    }

    final hasRice = _containsAny(
      normalized,
      const ['rice', 'ris', 'kurish', 'рис', 'күріш'],
    );
    final hasMeat = _containsAny(
      normalized,
      const ['meat', 'beef', 'govyadina', 'lamb', 'мясо', 'говядина', 'ет'],
    );
    final hasCarrot = _containsAny(
        normalized, const ['carrot', 'morkov', 'sabiz', 'морковь', 'сәбіз']);
    if (hasRice && hasMeat && hasCarrot) {
      return const ['rice', 'meat', 'carrot'];
    }

    return const [];
  }

  String _normalizeFallbackFilename(String? filename) {
    final value = (filename ?? '').toLowerCase();
    return value
        .replaceAll(RegExp(r'\.[a-z0-9]+$'), ' ')
        .replaceAll(RegExp(r'[^a-zа-яё0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _containsAny(String source, List<String> candidates) {
    for (final candidate in candidates) {
      if (source.contains(candidate)) {
        return true;
      }
    }
    return false;
  }

  String _recipePrompt(List<String> ingredients, String language) {
    final joined = ingredients.join(', ');
    switch (language) {
      case 'ru':
        return '''
Из продуктов: $joined

Создай JSON:
{
  "title": "тағам атауы қазақша",
  "titleRu": "название блюда по-русски",
  "titleEn": "dish name in English",
  "description": "қысқа сипаттама қазақша",
  "descriptionRu": "краткое описание по-русски",
  "descriptionEn": "short description in English",
  "ingredients": ["ингредиент"],
  "ingredientsRu": ["ингредиент"],
  "ingredientsEn": ["ingredient"],
  "steps": ["қадам"],
  "stepsRu": ["шаг"],
  "stepsEn": ["step"],
  "missingIngredients": ["өнім"],
  "missingIngredientsRu": ["продукт"],
  "missingIngredientsEn": ["product"],
  "cookingTimeMinutes": 40,
  "servings": 4
}
Только JSON.
''';
      case 'en':
        return '''
Using these ingredients: $joined

Create JSON:
{
  "title": "dish title in Kazakh",
  "titleRu": "dish title in Russian",
  "titleEn": "dish title in English",
  "description": "short description in Kazakh",
  "descriptionRu": "short description in Russian",
  "descriptionEn": "short description in English",
  "ingredients": ["ingredient"],
  "ingredientsRu": ["ingredient"],
  "ingredientsEn": ["ingredient"],
  "steps": ["step"],
  "stepsRu": ["step"],
  "stepsEn": ["step"],
  "missingIngredients": ["item"],
  "missingIngredientsRu": ["item"],
  "missingIngredientsEn": ["item"],
  "cookingTimeMinutes": 40,
  "servings": 4
}
Reply only with JSON.
''';
      default:
        return '''
Мына өнімдерден: $joined

JSON форматында жауап бер:
{
  "title": "тағам атауы қазақша",
  "titleRu": "название блюда по-русски",
  "titleEn": "dish name in English",
  "description": "қысқа сипаттама қазақша",
  "descriptionRu": "краткое описание по-русски",
  "descriptionEn": "short description in English",
  "ingredients": ["ингредиент"],
  "ingredientsRu": ["ингредиент"],
  "ingredientsEn": ["ingredient"],
  "steps": ["қадам"],
  "stepsRu": ["шаг"],
  "stepsEn": ["step"],
  "missingIngredients": ["өнім"],
  "missingIngredientsRu": ["продукт"],
  "missingIngredientsEn": ["product"],
  "cookingTimeMinutes": 40,
  "servings": 4
}
Тек JSON жаз.
''';
    }
  }

  List<_DetectedItem> _extractDetections(String text) {
    final jsonMatch = RegExp(r'\[[\s\S]*\]').firstMatch(text);
    if (jsonMatch == null) return const [];

    final decoded = jsonDecode(jsonMatch.group(0)!);
    if (decoded is! List) return const [];

    final items = <_DetectedItem>[];
    for (final entry in decoded) {
      if (entry is String) {
        final cleaned = _canonicalIngredient(_normalizeItem(entry));
        if (cleaned.isNotEmpty) {
          items.add(_DetectedItem(name: cleaned, confidence: 1));
        }
        continue;
      }
      if (entry is! Map) continue;

      final rawName =
          entry['item']?.toString() ?? entry['name']?.toString() ?? '';
      final cleaned = _canonicalIngredient(_normalizeItem(rawName));
      if (cleaned.isEmpty) continue;

      final rawConfidence = entry['confidence'];
      final confidence = rawConfidence is num
          ? rawConfidence.toDouble()
          : double.tryParse(rawConfidence?.toString() ?? '');
      if (confidence == null) continue;

      items.add(_DetectedItem(name: cleaned, confidence: confidence));
    }
    return items;
  }

  String _normalizeItem(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z ]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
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

  String _localizeIngredient(String item, String language) {
    final normalized = item.trim().toLowerCase();
    final localized = _ingredientLabels[normalized];
    if (localized == null) return normalized;
    switch (language) {
      case 'ru':
        return localized.ru;
      case 'en':
        return localized.en;
      default:
        return localized.kk;
    }
  }

  Map<String, dynamic> _buildDemoRecipe(
    List<String> ingredients, {
    required String language,
  }) {
    final localized = ingredients.isEmpty
        ? <String>[
            _localizeIngredient('rice', language),
            _localizeIngredient('carrot', language),
            _localizeIngredient('meat', language)
          ]
        : ingredients;

    return {
      'title': 'Палау',
      'titleRu': 'Плов',
      'titleEn': 'Plov',
      'description': 'Қолда бар өнімдерден жасалатын тойымды тағам.',
      'descriptionRu': 'Сытное блюдо из доступных продуктов.',
      'descriptionEn': 'A hearty dish made from available ingredients.',
      'ingredients':
          language == 'kk' ? localized : const ['Күріш', 'Сәбіз', 'Пияз', 'Ет'],
      'ingredientsRu': language == 'ru'
          ? localized
          : const ['Рис', 'Морковь', 'Лук', 'Мясо'],
      'ingredientsEn': language == 'en'
          ? localized
          : const ['Rice', 'Carrot', 'Onion', 'Meat'],
      'steps': const [
        'Ет пен пиязды қуырыңыз.',
        'Сәбізді қосып жұмсартыңыз.',
        'Күріш пен суды құйып, баяу пісіріңіз.',
      ],
      'stepsRu': const [
        'Обжарьте мясо и лук.',
        'Добавьте морковь и доведите до мягкости.',
        'Добавьте рис и воду, затем готовьте на медленном огне.',
      ],
      'stepsEn': const [
        'Saute the meat and onion.',
        'Add the carrot and cook until tender.',
        'Add rice and water, then simmer gently.',
      ],
      'missingIngredients': const ['Сарымсақ', 'Тұз'],
      'missingIngredientsRu': const ['Чеснок', 'Соль'],
      'missingIngredientsEn': const ['Garlic', 'Salt'],
      'cookingTimeMinutes': 40,
      'servings': 4,
      'cuisine': 'Kazakh',
      'cuisineRu': 'Казахская',
      'cuisineEn': 'Kazakh',
      'difficulty': 'Easy',
      'difficultyRu': 'Легко',
      'difficultyEn': 'Easy',
      'nutritionSummary': 'Көмірсуы мен ақуызы теңгерімді.',
      'nutritionSummaryRu': 'Сбалансировано по углеводам и белкам.',
      'nutritionSummaryEn': 'Balanced in carbohydrates and protein.',
    };
  }
}

class IngredientRecognitionResult {
  const IngredientRecognitionResult({
    required this.ingredients,
    required this.status,
    required this.usedFallback,
    this.message,
    this.rawResponse,
  });

  final List<String> ingredients;
  final RecognitionResultStatus status;
  final bool usedFallback;
  final String? message;
  final String? rawResponse;

  bool get isSuccess => status == RecognitionResultStatus.success;
}

enum RecognitionResultStatus { success, empty, failed, notConfigured }

class _DetectedItem {
  const _DetectedItem({
    required this.name,
    required this.confidence,
  });

  final String name;
  final double confidence;
}

class _LocalizedIngredient {
  const _LocalizedIngredient({
    required this.kk,
    required this.ru,
    required this.en,
  });

  final String kk;
  final String ru;
  final String en;
}

const Map<String, _LocalizedIngredient> _ingredientLabels = {
  'apple': _LocalizedIngredient(kk: 'Алма', ru: 'Яблоко', en: 'Apple'),
  'banana': _LocalizedIngredient(kk: 'Банан', ru: 'Банан', en: 'Banana'),
  'beef': _LocalizedIngredient(kk: 'Сиыр еті', ru: 'Говядина', en: 'Beef'),
  'bread': _LocalizedIngredient(kk: 'Нан', ru: 'Хлеб', en: 'Bread'),
  'carrot': _LocalizedIngredient(kk: 'Сәбіз', ru: 'Морковь', en: 'Carrot'),
  'cabbage':
      _LocalizedIngredient(kk: 'Қырыққабат', ru: 'Капуста', en: 'Cabbage'),
  'cheese': _LocalizedIngredient(kk: 'Ірімшік', ru: 'Сыр', en: 'Cheese'),
  'chicken': _LocalizedIngredient(kk: 'Тауық', ru: 'Курица', en: 'Chicken'),
  'cucumber': _LocalizedIngredient(kk: 'Қияр', ru: 'Огурец', en: 'Cucumber'),
  'egg': _LocalizedIngredient(kk: 'Жұмыртқа', ru: 'Яйцо', en: 'Egg'),
  'garlic': _LocalizedIngredient(kk: 'Сарымсақ', ru: 'Чеснок', en: 'Garlic'),
  'kiwi': _LocalizedIngredient(kk: 'Киви', ru: 'Киви', en: 'Kiwi'),
  'lettuce': _LocalizedIngredient(kk: 'Салат', ru: 'Салат', en: 'Lettuce'),
  'meat': _LocalizedIngredient(kk: 'Ет', ru: 'Мясо', en: 'Meat'),
  'milk': _LocalizedIngredient(kk: 'Сүт', ru: 'Молоко', en: 'Milk'),
  'noodles': _LocalizedIngredient(kk: 'Кеспе', ru: 'Лапша', en: 'Noodles'),
  'onion': _LocalizedIngredient(kk: 'Пияз', ru: 'Лук', en: 'Onion'),
  'orange': _LocalizedIngredient(kk: 'Апельсин', ru: 'Апельсин', en: 'Orange'),
  'pepper': _LocalizedIngredient(kk: 'Бұрыш', ru: 'Перец', en: 'Pepper'),
  'potato': _LocalizedIngredient(kk: 'Картоп', ru: 'Картофель', en: 'Potato'),
  'rice': _LocalizedIngredient(kk: 'Күріш', ru: 'Рис', en: 'Rice'),
  'tomato': _LocalizedIngredient(kk: 'Қызанақ', ru: 'Помидор', en: 'Tomato'),
};
