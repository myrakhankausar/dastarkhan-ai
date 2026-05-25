import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../models/recipe_model.dart';
import '../models/scan_history_model.dart';
import '../models/shopping_item_model.dart';
import '../models/subscription_model.dart';
import '../services/ai_recognition_service.dart';
import '../services/claude_service.dart';
import '../services/recipe_recommendation_service.dart';
import '../services/recipe_service.dart';
import '../services/storage_service.dart';

class DastarkhanRepository {
  DastarkhanRepository(
    this._recipeService,
    this._claudeService,
    this._recognitionService,
    this._storageService,
  );

  final RecipeService _recipeService;
  final ClaudeAIService _claudeService;
  final AIRecognitionService _recognitionService;
  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  Stream<List<RecipeModel>> watchUserRecipes(String uid) {
    return _recipeService.getUserRecipes(uid);
  }

  Stream<List<RecipeModel>> watchFavoriteRecipes(String uid) {
    return _recipeService.getFavoriteRecipes(uid);
  }

  Stream<List<ShoppingItemModel>> watchShoppingList(String uid) {
    return _recipeService.getShoppingListItems(uid);
  }

  Stream<List<ScanHistoryModel>> watchScanHistory(String uid) {
    return _recipeService.getScanHistory(uid);
  }

  Future<SubscriptionModel> getSubscription(String uid) {
    return _recipeService.getSubscription(uid);
  }

  List<RecipeModel> getMealRecommendations({
    required String language,
    String category = 'all',
  }) {
    return _recipeService.getMealRecommendations(
      language: language,
      category: category,
    );
  }

  List<RecipeRecommendation> getIngredientRecommendations({
    required List<String> ingredients,
    required String language,
    String category = 'all',
    int limit = 5,
  }) {
    return _recipeService.getRecommendationsForIngredients(
      ingredients: ingredients,
      language: language,
      category: category,
      limit: limit,
    );
  }

  Future<IngredientRecognitionResult> recognizeIngredients(
    Uint8List bytes, {
    String? filename,
    String? extension,
    String language = 'kk',
  }) async {
    final normalizedExtension = (extension ?? '').trim().toLowerCase();
    final mimeType = switch (normalizedExtension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    if (_recognitionService.isConfigured) {
      final result = await _recognitionService.recognizeIngredients(
        bytes,
        mimeType: mimeType,
      );

      final mappedStatus = switch (result.status) {
        RecognitionStatus.success => RecognitionResultStatus.success,
        RecognitionStatus.empty => RecognitionResultStatus.empty,
        RecognitionStatus.failed => RecognitionResultStatus.failed,
        RecognitionStatus.notConfigured =>
          RecognitionResultStatus.notConfigured,
      };

      if (mappedStatus == RecognitionResultStatus.success) {
        return IngredientRecognitionResult(
          ingredients: _localizeRecognitionIngredients(
            result.ingredients,
            language,
          ),
          status: mappedStatus,
          usedFallback: false,
          message: result.message,
        );
      }
    }

    return _claudeService.recognizeIngredients(
      bytes,
      filename: filename,
      extension: extension,
      language: language,
    );
  }

  IngredientRecognitionResult buildFallbackRecognition({
    String? filename,
    String language = 'kk',
  }) {
    return _claudeService.fallbackRecognition(
      filename: filename,
      language: language,
    );
  }

  Future<Map<String, dynamic>> generateRecipe(
    List<String> ingredients, {
    required String language,
  }) {
    return _claudeService.generateRecipe(ingredients, language: language);
  }

  Future<RecipeModel> createRecipeFromAi({
    required String uid,
    required List<String> detectedIngredients,
    required String language,
    required Map<String, dynamic> recipeData,
    String? scanImageUrl,
  }) async {
    final localizedIngredients = _localizeIngredientList(
      List<String>.from(recipeData['ingredients'] ?? const []),
    );
    final localizedRecognizedIngredients =
        _localizeIngredientList(detectedIngredients);
    final localizedMissingIngredients = recipeData['missingIngredients'] != null
        ? _localizeIngredientList(
            List<String>.from(recipeData['missingIngredients']),
          )
        : null;

    final recipe = RecipeModel(
      id: _uuid.v4(),
      ownerId: uid,
      title: (recipeData['title'] ?? 'Рецепт').toString(),
      titleRu:
          (recipeData['titleRu'] ?? recipeData['title'] ?? 'Рецепт').toString(),
      titleEn: (recipeData['titleEn'] ??
              recipeData['titleRu'] ??
              recipeData['title'] ??
              'Recipe')
          .toString(),
      description: (recipeData['description'] ?? '').toString(),
      descriptionRu:
          (recipeData['descriptionRu'] ?? recipeData['description'] ?? '')
              .toString(),
      descriptionEn: (recipeData['descriptionEn'] ??
              recipeData['descriptionRu'] ??
              recipeData['description'] ??
              '')
          .toString(),
      ingredients: localizedIngredients.kk,
      ingredientsRu: localizedIngredients.ru,
      ingredientsEn: localizedIngredients.en,
      recognizedIngredients: localizedRecognizedIngredients.kk,
      recognizedIngredientsRu: localizedRecognizedIngredients.ru,
      recognizedIngredientsEn: localizedRecognizedIngredients.en,
      steps: List<String>.from(recipeData['steps'] ?? const []),
      stepsRu: List<String>.from(
        recipeData['stepsRu'] ?? recipeData['steps'] ?? const [],
      ),
      stepsEn: List<String>.from(
        recipeData['stepsEn'] ??
            recipeData['stepsRu'] ??
            recipeData['steps'] ??
            const [],
      ),
      cookingTimeMinutes: (recipeData['cookingTimeMinutes'] ?? 30) as int,
      servings: (recipeData['servings'] ?? 4) as int,
      missingIngredients: localizedMissingIngredients?.kk,
      missingIngredientsRu: localizedMissingIngredients?.ru,
      missingIngredientsEn: localizedMissingIngredients?.en,
      language: language,
      cuisine: (recipeData['cuisine'] ?? 'Kazakh').toString(),
      cuisineRu:
          (recipeData['cuisineRu'] ?? recipeData['cuisine'] ?? 'Казахская')
              .toString(),
      cuisineEn: (recipeData['cuisineEn'] ??
              recipeData['cuisineRu'] ??
              recipeData['cuisine'] ??
              'Kazakh')
          .toString(),
      difficulty: (recipeData['difficulty'] ?? 'Easy').toString(),
      difficultyRu:
          (recipeData['difficultyRu'] ?? recipeData['difficulty'] ?? 'Легко')
              .toString(),
      difficultyEn: (recipeData['difficultyEn'] ??
              recipeData['difficultyRu'] ??
              recipeData['difficulty'] ??
              'Easy')
          .toString(),
      nutritionSummary: recipeData['nutritionSummary']?.toString(),
      nutritionSummaryRu: recipeData['nutritionSummaryRu']?.toString() ??
          recipeData['nutritionSummary']?.toString(),
      nutritionSummaryEn: recipeData['nutritionSummaryEn']?.toString() ??
          recipeData['nutritionSummaryRu']?.toString() ??
          recipeData['nutritionSummary']?.toString(),
      partnerReferralUrl: _recipeService.buildPartnerReferralUrl(
        recipeData['missingIngredients'] != null
            ? List<String>.from(recipeData['missingIngredients'])
            : const [],
      ),
      scanImageUrl: scanImageUrl,
      createdAt: DateTime.now(),
    );

    await _recipeService.saveRecipe(uid, recipe);
    return recipe;
  }

  Future<RecipeModel> createRecipeFromRecommendation({
    required String uid,
    required RecipeModel recipe,
    required List<String> detectedIngredients,
    required String language,
    String? scanImageUrl,
  }) {
    return _recipeService.createRecipeFromRecommendation(
      uid: uid,
      recipe: recipe,
      detectedIngredients: detectedIngredients,
      language: language,
      scanImageUrl: scanImageUrl,
    );
  }

  Future<String?> uploadScanImage({
    required Uint8List bytes,
    required String uid,
    required String extension,
  }) {
    return _storageService.uploadScanImage(
      bytes: bytes,
      uid: uid,
      scanId: _uuid.v4(),
      extension: extension,
    );
  }

  Future<String?> uploadUserAvatar({
    required Uint8List bytes,
    required String uid,
    required String extension,
  }) {
    return _storageService.uploadUserAvatar(
      bytes: bytes,
      uid: uid,
      extension: extension,
    );
  }

  Future<String> saveRecipe({
    required String uid,
    required RecipeModel recipe,
  }) {
    return _recipeService.saveRecipe(uid, recipe);
  }

  Future<void> toggleFavorite({
    required String uid,
    required RecipeModel recipe,
    required bool isFavorite,
  }) {
    return _recipeService.setFavorite(
        uid: uid, recipe: recipe, isFavorite: isFavorite);
  }

  Future<void> saveShoppingItems({
    required String uid,
    required RecipeModel recipe,
    required List<String> ingredients,
  }) {
    return _recipeService.addMissingIngredientsToShoppingList(
      uid: uid,
      recipe: recipe,
      ingredients: ingredients,
    );
  }

  Future<void> saveScanHistory({
    required String uid,
    required List<String> ingredients,
    required String language,
    String? imageUrl,
    List<String> recipeIds = const [],
  }) {
    return _recipeService.recordScanHistory(
      uid: uid,
      ingredients: ingredients,
      imageUrl: imageUrl,
      language: language,
      generatedRecipeIds: recipeIds,
    );
  }

  List<String> _localizeRecognitionIngredients(
    List<String> items,
    String language,
  ) {
    return items
        .map((item) => _translateIngredientName(item, language))
        .toSet()
        .toList(growable: false);
  }

  Future<void> deleteRecipe({
    required String uid,
    required RecipeModel recipe,
  }) {
    return _recipeService.deleteRecipe(uid, recipe.id);
  }

  Future<void> updateSubscription({
    required String uid,
    required bool isPremium,
    String subscriptionType = 'monthly',
    double pricePerMonth = 2.99,
  }) {
    return _recipeService.updateSubscription(
      uid: uid,
      isPremium: isPremium,
      subscriptionType: subscriptionType,
      pricePerMonth: pricePerMonth,
    );
  }

  Future<void> updateShoppingItem(ShoppingItemModel item) {
    return _recipeService.updateShoppingItem(item);
  }

  Future<void> deleteShoppingItem({
    required String uid,
    required String itemId,
  }) {
    return _recipeService.deleteShoppingItem(uid: uid, itemId: itemId);
  }

  Future<void> addManualShoppingItem({
    required String uid,
    required String title,
    String category = 'other',
    String quantity = '',
  }) {
    return _recipeService.addManualShoppingItem(
      uid: uid,
      title: title,
      category: category,
      quantity: quantity,
    );
  }

  _LocalizedList _localizeIngredientList(List<String> items) {
    return _LocalizedList(
      kk: items.map((item) => _translateIngredientLine(item, 'kk')).toList(),
      ru: items.map((item) => _translateIngredientLine(item, 'ru')).toList(),
      en: items.map((item) => _translateIngredientLine(item, 'en')).toList(),
    );
  }

  String _translateIngredientLine(String value, String language) {
    final normalized = value.trim();
    if (normalized.isEmpty) return normalized;

    final separators = [' - ', ' — ', ': '];
    for (final separator in separators) {
      if (normalized.contains(separator)) {
        final parts = normalized.split(separator);
        if (parts.length >= 2) {
          final head = _translateIngredientName(parts.first.trim(), language);
          final tail = parts.sublist(1).join(separator).trim();
          return '$head$separator$tail';
        }
      }
    }

    return _translateIngredientName(normalized, language);
  }

  String _translateIngredientName(String value, String language) {
    final key = value.toLowerCase();
    final match = _ingredientDictionary[key];
    if (match == null) return value;
    switch (language) {
      case 'ru':
        return match.ru;
      case 'en':
        return match.en;
      default:
        return match.kk;
    }
  }

  static const Map<String, _IngredientName> _ingredientDictionary = {
    'ет': _IngredientName('Ет', 'Мясо', 'Meat'),
    'meat': _IngredientName('Ет', 'Мясо', 'Meat'),
    'сиыр еті': _IngredientName('Сиыр еті', 'Говядина', 'Beef'),
    'beef': _IngredientName('Сиыр еті', 'Говядина', 'Beef'),
    'тауық еті': _IngredientName('Тауық еті', 'Курица', 'Chicken'),
    'chicken': _IngredientName('Тауық еті', 'Курица', 'Chicken'),
    'жылқы еті': _IngredientName('Жылқы еті', 'Конина', 'Horse meat'),
    'пияз': _IngredientName('Пияз', 'Лук', 'Onion'),
    'onion': _IngredientName('Пияз', 'Лук', 'Onion'),
    'жуа': _IngredientName('Жуа', 'Зеленый лук', 'Green onion'),
    'сарымсақ': _IngredientName('Сарымсақ', 'Чеснок', 'Garlic'),
    'garlic': _IngredientName('Сарымсақ', 'Чеснок', 'Garlic'),
    'картоп': _IngredientName('Картоп', 'Картофель', 'Potato'),
    'potato': _IngredientName('Картоп', 'Картофель', 'Potato'),
    'сәбіз': _IngredientName('Сәбіз', 'Морковь', 'Carrot'),
    'carrot': _IngredientName('Сәбіз', 'Морковь', 'Carrot'),
    'қызанақ': _IngredientName('Қызанақ', 'Помидор', 'Tomato'),
    'tomato': _IngredientName('Қызанақ', 'Помидор', 'Tomato'),
    'қияр': _IngredientName('Қияр', 'Огурец', 'Cucumber'),
    'cucumber': _IngredientName('Қияр', 'Огурец', 'Cucumber'),
    'күріш': _IngredientName('Күріш', 'Рис', 'Rice'),
    'rice': _IngredientName('Күріш', 'Рис', 'Rice'),
    'сүт': _IngredientName('Сүт', 'Молоко', 'Milk'),
    'milk': _IngredientName('Сүт', 'Молоко', 'Milk'),
    'ірімшік': _IngredientName('Ірімшік', 'Сыр', 'Cheese'),
    'cheese': _IngredientName('Ірімшік', 'Сыр', 'Cheese'),
    'жұмыртқа': _IngredientName('Жұмыртқа', 'Яйцо', 'Egg'),
    'egg': _IngredientName('Жұмыртқа', 'Яйцо', 'Egg'),
    'май': _IngredientName('Май', 'Масло', 'Oil'),
    'oil': _IngredientName('Май', 'Масло', 'Oil'),
    'ұн': _IngredientName('Ұн', 'Мука', 'Flour'),
    'flour': _IngredientName('Ұн', 'Мука', 'Flour'),
    'тұз': _IngredientName('Тұз', 'Соль', 'Salt'),
    'salt': _IngredientName('Тұз', 'Соль', 'Salt'),
    'қара бұрыш': _IngredientName('Қара бұрыш', 'Черный перец', 'Black pepper'),
    'black pepper':
        _IngredientName('Қара бұрыш', 'Черный перец', 'Black pepper'),
    'бұрыш': _IngredientName('Бұрыш', 'Перец', 'Pepper'),
    'pepper': _IngredientName('Бұрыш', 'Перец', 'Pepper'),
    'қамыр': _IngredientName('Қамыр', 'Тесто', 'Dough'),
    'dough': _IngredientName('Қамыр', 'Тесто', 'Dough'),
    'кеспе': _IngredientName('Кеспе', 'Лапша', 'Noodles'),
    'noodles': _IngredientName('Кеспе', 'Лапша', 'Noodles'),
    'томат тұздығы':
        _IngredientName('Томат тұздығы', 'Томатный соус', 'Tomato sauce'),
    'tomato sauce':
        _IngredientName('Томат тұздығы', 'Томатный соус', 'Tomato sauce'),
  };
}

class _LocalizedList {
  const _LocalizedList({
    required this.kk,
    required this.ru,
    required this.en,
  });

  final List<String> kk;
  final List<String> ru;
  final List<String> en;
}

class _IngredientName {
  const _IngredientName(this.kk, this.ru, this.en);

  final String kk;
  final String ru;
  final String en;
}
