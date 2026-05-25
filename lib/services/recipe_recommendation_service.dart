import '../models/recipe_model.dart';
import '../utils/recipe_image_catalog.dart';

class RecipeRecommendation {
  const RecipeRecommendation({
    required this.recipe,
    required this.score,
    required this.matchedIngredients,
    required this.missingIngredients,
  });

  final RecipeModel recipe;
  final double score;
  final List<String> matchedIngredients;
  final List<String> missingIngredients;
}

class RecipeRecommendationService {
  const RecipeRecommendationService();

  List<RecipeModel> catalog({
    required String language,
    String category = 'all',
  }) {
    final normalizedCategory = category.trim().toLowerCase();
    return _recipes
        .where(
          (recipe) =>
              normalizedCategory == 'all' ||
              recipe.category == normalizedCategory,
        )
        .map((recipe) => _buildRecipeModel(recipe, language: language))
        .toList(growable: false);
  }

  List<RecipeRecommendation> recommendRecipes({
    required List<String> ingredients,
    required String language,
    String category = 'all',
    int limit = 5,
  }) {
    final normalizedInputs = normalizeIngredients(ingredients).toSet();
    if (normalizedInputs.isEmpty) {
      return const [];
    }

    final normalizedCategory = category.trim().toLowerCase();
    final matches = <RecipeRecommendation>[];

    for (final recipe in _recipes) {
      if (normalizedCategory != 'all' &&
          recipe.category != normalizedCategory) {
        continue;
      }

      final requiredMatches = recipe.requiredIngredients
          .where(normalizedInputs.contains)
          .toList(growable: false);
      if (requiredMatches.length < recipe.minimumRequiredMatches) {
        continue;
      }

      final optionalMatches = recipe.optionalIngredients
          .where(normalizedInputs.contains)
          .toList(growable: false);
      final matchedIngredients = {
        ...requiredMatches,
        ...optionalMatches,
      }.toList(growable: false);

      final missingIngredients = recipe.displayMissingIngredients
          .where((item) => !normalizedInputs.contains(item))
          .toList(growable: false);
      final requiredCoverage =
          requiredMatches.length / recipe.requiredIngredients.length;
      final inputCoverage = matchedIngredients.length / normalizedInputs.length;
      final exactFocusMatch = _isExactFocusMatch(normalizedInputs, recipe);
      final strongFocusMatch = _isStrongFocusMatch(normalizedInputs, recipe);

      var score = (requiredMatches.length * 32) +
          (optionalMatches.length * 10) +
          (requiredCoverage * 22) +
          (inputCoverage * 18) +
          recipe.priority;

      if (strongFocusMatch) {
        score += recipe.focusBoost;
      }
      if (exactFocusMatch) {
        score += recipe.exactFocusBoost;
      }

      if (recipe.requiredIngredients.length == 1 &&
          normalizedInputs.length == 1 &&
          requiredMatches.length == 1) {
        score += 12;
      }

      score -= missingIngredients.length * 1.2;

      final baseRecipe = _buildRecipeModel(
        recipe,
        language: language,
        recognizedIngredients: matchedIngredients,
        missingIngredients: missingIngredients,
      );

      matches.add(
        RecipeRecommendation(
          recipe: baseRecipe,
          score: score,
          matchedIngredients:
              _localizeIngredientKeys(matchedIngredients, language),
          missingIngredients:
              _localizeIngredientKeys(missingIngredients, language),
        ),
      );
    }

    matches.sort((a, b) {
      final scoreCompare = b.score.compareTo(a.score);
      if (scoreCompare != 0) return scoreCompare;

      final matchedCompare =
          b.matchedIngredients.length.compareTo(a.matchedIngredients.length);
      if (matchedCompare != 0) return matchedCompare;

      final missingCompare =
          a.missingIngredients.length.compareTo(b.missingIngredients.length);
      if (missingCompare != 0) return missingCompare;

      return a.recipe.cookingTimeMinutes.compareTo(b.recipe.cookingTimeMinutes);
    });

    return matches.take(limit).toList(growable: false);
  }

  List<String> normalizeIngredients(List<String> inputs) {
    final normalized = <String>{};
    for (final item in inputs) {
      final canonical = normalizeIngredient(item);
      if (canonical != null) {
        normalized.add(canonical);
      }
    }
    return normalized.toList(growable: false);
  }

  String? normalizeIngredient(String value) {
    final normalized = _clean(value);
    if (normalized.isEmpty) return null;

    for (final entry in _aliasEntries) {
      if (normalized.contains(entry.alias)) {
        return entry.key;
      }
    }

    return null;
  }

  RecipeModel createUserRecipeFromRecommendation({
    required RecipeModel recipe,
    required String uid,
    required String language,
    required List<String> detectedIngredients,
    String? scanImageUrl,
    required String id,
  }) {
    final normalizedDetected = normalizeIngredients(detectedIngredients);
    final missing =
        recipe.localizedMissingIngredients(language) ?? const <String>[];
    final normalizedMissing = _normalizeLocalizedIngredients(missing);

    return recipe.copyWith(
      id: id,
      ownerId: uid,
      language: language,
      recognizedIngredients: _localizeIngredientKeys(normalizedDetected, 'kk'),
      recognizedIngredientsRu:
          _localizeIngredientKeys(normalizedDetected, 'ru'),
      recognizedIngredientsEn:
          _localizeIngredientKeys(normalizedDetected, 'en'),
      missingIngredients: _localizeIngredientKeys(normalizedMissing, 'kk'),
      missingIngredientsRu: _localizeIngredientKeys(normalizedMissing, 'ru'),
      missingIngredientsEn: _localizeIngredientKeys(normalizedMissing, 'en'),
      scanImageUrl: scanImageUrl,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  bool _isStrongFocusMatch(
      Set<String> normalizedInputs, _RecipeBlueprint recipe) {
    if (recipe.focusIngredients.isEmpty) return false;
    return recipe.focusIngredients.every(normalizedInputs.contains);
  }

  bool _isExactFocusMatch(
      Set<String> normalizedInputs, _RecipeBlueprint recipe) {
    return _isStrongFocusMatch(normalizedInputs, recipe) &&
        normalizedInputs.length == recipe.focusIngredients.length;
  }

  List<String> _normalizeLocalizedIngredients(List<String> items) {
    return items
        .map(normalizeIngredient)
        .whereType<String>()
        .toList(growable: false);
  }

  RecipeModel _buildRecipeModel(
    _RecipeBlueprint blueprint, {
    required String language,
    List<String> recognizedIngredients = const [],
    List<String> missingIngredients = const [],
  }) {
    final ingredientKeys = {
      ...blueprint.requiredIngredients,
      ...blueprint.optionalIngredients,
    }.toList(growable: false);

    return RecipeModel(
      id: blueprint.id,
      title: blueprint.nameKk,
      titleRu: blueprint.nameRu,
      titleEn: blueprint.nameEn,
      description: blueprint.descriptionKk,
      descriptionRu: blueprint.descriptionRu,
      descriptionEn: blueprint.descriptionEn,
      ingredients: _localizeIngredientKeys(ingredientKeys, 'kk'),
      ingredientsRu: _localizeIngredientKeys(ingredientKeys, 'ru'),
      ingredientsEn: _localizeIngredientKeys(ingredientKeys, 'en'),
      recognizedIngredients:
          _localizeIngredientKeys(recognizedIngredients, 'kk'),
      recognizedIngredientsRu:
          _localizeIngredientKeys(recognizedIngredients, 'ru'),
      recognizedIngredientsEn:
          _localizeIngredientKeys(recognizedIngredients, 'en'),
      steps: blueprint.stepsKk,
      stepsRu: blueprint.stepsRu,
      stepsEn: blueprint.stepsEn,
      cookingTimeMinutes: blueprint.cookTime,
      servings: blueprint.servings,
      rating: blueprint.rating,
      missingIngredients: missingIngredients.isEmpty
          ? null
          : _localizeIngredientKeys(missingIngredients, 'kk'),
      missingIngredientsRu: missingIngredients.isEmpty
          ? null
          : _localizeIngredientKeys(missingIngredients, 'ru'),
      missingIngredientsEn: missingIngredients.isEmpty
          ? null
          : _localizeIngredientKeys(missingIngredients, 'en'),
      language: language,
      category: blueprint.category,
      cuisine: blueprint.cuisineKk,
      cuisineRu: blueprint.cuisineRu,
      cuisineEn: blueprint.cuisineEn,
      difficulty: 'Жеңіл',
      difficultyRu: 'Легко',
      difficultyEn: 'Easy',
      imageUrl: RecipeImageCatalog.imageForRecipe(
        id: blueprint.id,
        title: blueprint.nameKk,
        titleRu: blueprint.nameRu,
        titleEn: blueprint.nameEn,
      ),
      nutritionSummary: null,
      nutritionSummaryRu: null,
      nutritionSummaryEn: null,
      createdAt: DateTime(2026, 5, 18),
      updatedAt: DateTime(2026, 5, 18),
    );
  }

  List<String> _localizeIngredientKeys(List<String> keys, String language) {
    return keys
        .map((key) => _localizeIngredientKey(key, language))
        .toList(growable: false);
  }

  String _localizeIngredientKey(String key, String language) {
    final localized = _ingredientMap[key];
    if (localized == null) return key;
    switch (language) {
      case 'ru':
        return localized.ru;
      case 'en':
        return localized.en;
      default:
        return localized.kk;
    }
  }

  String _clean(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[0-9]'), ' ')
        .replaceAll(RegExp(r'[_\-\.,:;!?"()\[\]/\\]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class _RecipeBlueprint {
  const _RecipeBlueprint({
    required this.id,
    required this.nameKk,
    required this.nameRu,
    required this.nameEn,
    required this.descriptionKk,
    required this.descriptionRu,
    required this.descriptionEn,
    required this.requiredIngredients,
    required this.optionalIngredients,
    required this.displayMissingIngredients,
    required this.minimumRequiredMatches,
    required this.focusIngredients,
    required this.focusBoost,
    required this.exactFocusBoost,
    required this.priority,
    required this.category,
    required this.cookTime,
    required this.servings,
    required this.stepsKk,
    required this.stepsRu,
    required this.stepsEn,
    required this.cuisineKk,
    required this.cuisineRu,
    required this.cuisineEn,
    required this.rating,
  });

  final String id;
  final String nameKk;
  final String nameRu;
  final String nameEn;
  final String descriptionKk;
  final String descriptionRu;
  final String descriptionEn;
  final List<String> requiredIngredients;
  final List<String> optionalIngredients;
  final List<String> displayMissingIngredients;
  final int minimumRequiredMatches;
  final List<String> focusIngredients;
  final double focusBoost;
  final double exactFocusBoost;
  final double priority;
  final String category;
  final int cookTime;
  final int servings;
  final List<String> stepsKk;
  final List<String> stepsRu;
  final List<String> stepsEn;
  final String cuisineKk;
  final String cuisineRu;
  final String cuisineEn;
  final double rating;
}

class _IngredientAlias {
  const _IngredientAlias({
    required this.key,
    required this.alias,
  });

  final String key;
  final String alias;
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

const Map<String, _LocalizedIngredient> _ingredientMap = {
  'apple': _LocalizedIngredient(kk: 'Алма', ru: 'Яблоко', en: 'Apple'),
  'banana': _LocalizedIngredient(kk: 'Банан', ru: 'Банан', en: 'Banana'),
  'orange': _LocalizedIngredient(kk: 'Апельсин', ru: 'Апельсин', en: 'Orange'),
  'kiwi': _LocalizedIngredient(kk: 'Киви', ru: 'Киви', en: 'Kiwi'),
  'berries': _LocalizedIngredient(kk: 'Жидек', ru: 'Ягоды', en: 'Berries'),
  'rice': _LocalizedIngredient(kk: 'Күріш', ru: 'Рис', en: 'Rice'),
  'carrot': _LocalizedIngredient(kk: 'Сәбіз', ru: 'Морковь', en: 'Carrot'),
  'onion': _LocalizedIngredient(kk: 'Пияз', ru: 'Лук', en: 'Onion'),
  'meat': _LocalizedIngredient(kk: 'Ет', ru: 'Мясо', en: 'Meat'),
  'potato': _LocalizedIngredient(kk: 'Картоп', ru: 'Картофель', en: 'Potato'),
  'milk': _LocalizedIngredient(kk: 'Сүт', ru: 'Молоко', en: 'Milk'),
  'yogurt': _LocalizedIngredient(kk: 'Йогурт', ru: 'Йогурт', en: 'Yogurt'),
  'honey': _LocalizedIngredient(kk: 'Бал', ru: 'Мед', en: 'Honey'),
  'sugar': _LocalizedIngredient(kk: 'Қант', ru: 'Сахар', en: 'Sugar'),
  'water': _LocalizedIngredient(kk: 'Су', ru: 'Вода', en: 'Water'),
  'butter': _LocalizedIngredient(
    kk: 'Сары май',
    ru: 'Сливочное масло',
    en: 'Butter',
  ),
  'cream': _LocalizedIngredient(kk: 'Кілегей', ru: 'Сливки', en: 'Cream'),
  'cheese': _LocalizedIngredient(kk: 'Ірімшік', ru: 'Сыр', en: 'Cheese'),
  'garlic': _LocalizedIngredient(kk: 'Сарымсақ', ru: 'Чеснок', en: 'Garlic'),
  'salt': _LocalizedIngredient(kk: 'Тұз', ru: 'Соль', en: 'Salt'),
  'black pepper': _LocalizedIngredient(
    kk: 'Қара бұрыш',
    ru: 'Черный перец',
    en: 'Black pepper',
  ),
  'pepper': _LocalizedIngredient(kk: 'Бұрыш', ru: 'Перец', en: 'Pepper'),
  'paprika': _LocalizedIngredient(kk: 'Паприка', ru: 'Паприка', en: 'Paprika'),
  'herbs': _LocalizedIngredient(kk: 'Шөптер', ru: 'Травы', en: 'Herbs'),
  'olive oil': _LocalizedIngredient(
    kk: 'Зәйтүн майы',
    ru: 'Оливковое масло',
    en: 'Olive oil',
  ),
  'vegetable oil': _LocalizedIngredient(
    kk: 'Өсімдік майы',
    ru: 'Растительное масло',
    en: 'Vegetable oil',
  ),
  'oil': _LocalizedIngredient(kk: 'Май', ru: 'Масло', en: 'Oil'),
  'flour': _LocalizedIngredient(kk: 'Ұн', ru: 'Мука', en: 'Flour'),
  'egg': _LocalizedIngredient(kk: 'Жұмыртқа', ru: 'Яйцо', en: 'Egg'),
  'cinnamon': _LocalizedIngredient(kk: 'Даршын', ru: 'Корица', en: 'Cinnamon'),
  'cumin': _LocalizedIngredient(kk: 'Зире', ru: 'Зира', en: 'Cumin'),
  'plov spices': _LocalizedIngredient(
    kk: 'Палауға арналған дәмдеуіштер',
    ru: 'Специи для плова',
    en: 'Plov spices',
  ),
};

final List<_IngredientAlias> _aliasEntries = [
  const _IngredientAlias(key: 'apple', alias: 'алма'),
  const _IngredientAlias(key: 'apple', alias: 'яблоко'),
  const _IngredientAlias(key: 'apple', alias: 'apple'),
  const _IngredientAlias(key: 'banana', alias: 'банан'),
  const _IngredientAlias(key: 'banana', alias: 'banana'),
  const _IngredientAlias(key: 'orange', alias: 'апельсин'),
  const _IngredientAlias(key: 'orange', alias: 'orange'),
  const _IngredientAlias(key: 'orange', alias: 'oranges'),
  const _IngredientAlias(key: 'kiwi', alias: 'киви'),
  const _IngredientAlias(key: 'kiwi', alias: 'kiwi'),
  const _IngredientAlias(key: 'berries', alias: 'жидек'),
  const _IngredientAlias(key: 'berries', alias: 'ягод'),
  const _IngredientAlias(key: 'berries', alias: 'berries'),
  const _IngredientAlias(key: 'berries', alias: 'berry'),
  const _IngredientAlias(key: 'rice', alias: 'күріш'),
  const _IngredientAlias(key: 'rice', alias: 'рис'),
  const _IngredientAlias(key: 'rice', alias: 'rice'),
  const _IngredientAlias(key: 'carrot', alias: 'сәбіз'),
  const _IngredientAlias(key: 'carrot', alias: 'морковь'),
  const _IngredientAlias(key: 'carrot', alias: 'carrot'),
  const _IngredientAlias(key: 'onion', alias: 'пияз'),
  const _IngredientAlias(key: 'onion', alias: 'лук'),
  const _IngredientAlias(key: 'onion', alias: 'onion'),
  const _IngredientAlias(key: 'meat', alias: 'ет'),
  const _IngredientAlias(key: 'meat', alias: 'мясо'),
  const _IngredientAlias(key: 'meat', alias: 'говядина'),
  const _IngredientAlias(key: 'meat', alias: 'баранина'),
  const _IngredientAlias(key: 'meat', alias: 'beef'),
  const _IngredientAlias(key: 'meat', alias: 'lamb'),
  const _IngredientAlias(key: 'meat', alias: 'meat'),
  const _IngredientAlias(key: 'potato', alias: 'картоп'),
  const _IngredientAlias(key: 'potato', alias: 'картофель'),
  const _IngredientAlias(key: 'potato', alias: 'картошка'),
  const _IngredientAlias(key: 'potato', alias: 'potato'),
  const _IngredientAlias(key: 'potato', alias: 'potatoes'),
  const _IngredientAlias(key: 'milk', alias: 'сүт'),
  const _IngredientAlias(key: 'milk', alias: 'молоко'),
  const _IngredientAlias(key: 'milk', alias: 'milk'),
  const _IngredientAlias(key: 'yogurt', alias: 'йогурт'),
  const _IngredientAlias(key: 'yogurt', alias: 'yogurt'),
  const _IngredientAlias(key: 'honey', alias: 'бал'),
  const _IngredientAlias(key: 'honey', alias: 'мед'),
  const _IngredientAlias(key: 'honey', alias: 'honey'),
  const _IngredientAlias(key: 'garlic', alias: 'сарымсақ'),
  const _IngredientAlias(key: 'garlic', alias: 'чеснок'),
  const _IngredientAlias(key: 'garlic', alias: 'garlic'),
  const _IngredientAlias(key: 'salt', alias: 'тұз'),
  const _IngredientAlias(key: 'salt', alias: 'соль'),
  const _IngredientAlias(key: 'salt', alias: 'salt'),
  const _IngredientAlias(key: 'pepper', alias: 'бұрыш'),
  const _IngredientAlias(key: 'pepper', alias: 'перец'),
  const _IngredientAlias(key: 'pepper', alias: 'pepper'),
];

const List<_RecipeBlueprint> _recipes = [
  _RecipeBlueprint(
    id: 'recipe-country-potatoes',
    nameKk: 'Картоп wedges',
    nameRu: 'Картошка по-деревенски',
    nameEn: 'Country-style Potatoes',
    descriptionKk: 'Шикі картопқа ең жақын келетін қытырлақ пештік нұсқа.',
    descriptionRu: 'Самый прямой и реалистичный рецепт для сырого картофеля.',
    descriptionEn: 'The closest direct recipe match for raw potatoes.',
    requiredIngredients: ['potato'],
    optionalIngredients: [
      'olive oil',
      'paprika',
      'garlic',
      'salt',
      'black pepper',
      'herbs'
    ],
    displayMissingIngredients: [
      'olive oil',
      'paprika',
      'garlic',
      'salt',
      'black pepper',
      'herbs'
    ],
    minimumRequiredMatches: 1,
    focusIngredients: ['potato'],
    focusBoost: 18,
    exactFocusBoost: 26,
    priority: 18,
    category: 'side_dishes',
    cookTime: 35,
    servings: 3,
    stepsKk: [
      'Картопты тілімдеп тураңыз.',
      'Май мен дәмдеуіштерге араластырыңыз.',
      'Пеште қызарғанша пісіріңіз.'
    ],
    stepsRu: [
      'Нарежьте картофель дольками.',
      'Смешайте с маслом и специями.',
      'Запекайте до золотистой корочки.'
    ],
    stepsEn: [
      'Cut the potatoes into wedges.',
      'Coat with oil and spices.',
      'Bake until golden and crisp.'
    ],
    cuisineKk: 'Гарнир',
    cuisineRu: 'Гарнир',
    cuisineEn: 'Side dish',
    rating: 4.9,
  ),
  _RecipeBlueprint(
    id: 'recipe-potato-wedges',
    nameKk: 'Картоп wedges',
    nameRu: 'Картофельные дольки',
    nameEn: 'Potato Wedges',
    descriptionKk: 'Дәмдеуішпен пісірілген қытырлақ картоп.',
    descriptionRu: 'Хрустящие картофельные дольки со специями.',
    descriptionEn: 'Seasoned potato wedges baked until crisp.',
    requiredIngredients: ['potato'],
    optionalIngredients: ['olive oil', 'paprika', 'salt', 'black pepper'],
    displayMissingIngredients: ['olive oil', 'paprika', 'salt', 'black pepper'],
    minimumRequiredMatches: 1,
    focusIngredients: ['potato'],
    focusBoost: 14,
    exactFocusBoost: 20,
    priority: 14,
    category: 'side_dishes',
    cookTime: 30,
    servings: 2,
    stepsKk: [
      'Картопты бөліктерге кесіңіз.',
      'Май мен паприка қосыңыз.',
      'Пеште қытырлақ болғанша ұстаңыз.'
    ],
    stepsRu: [
      'Нарежьте картофель дольками.',
      'Добавьте масло и паприку.',
      'Запекайте до хрустящей корочки.'
    ],
    stepsEn: [
      'Slice the potatoes into wedges.',
      'Add oil and paprika.',
      'Bake until crisp.'
    ],
    cuisineKk: 'Гарнир',
    cuisineRu: 'Гарнир',
    cuisineEn: 'Side dish',
    rating: 4.8,
  ),
  _RecipeBlueprint(
    id: 'recipe-mashed-potatoes',
    nameKk: 'Картоп пюресі',
    nameRu: 'Картофельное пюре',
    nameEn: 'Mashed Potatoes',
    descriptionKk: 'Жұмсақ әрі кремді классикалық гарнир.',
    descriptionRu: 'Нежное классическое картофельное пюре.',
    descriptionEn: 'A classic creamy mashed potato side.',
    requiredIngredients: ['potato'],
    optionalIngredients: ['milk', 'butter', 'salt'],
    displayMissingIngredients: ['milk', 'butter', 'salt'],
    minimumRequiredMatches: 1,
    focusIngredients: ['potato'],
    focusBoost: 10,
    exactFocusBoost: 15,
    priority: 10,
    category: 'side_dishes',
    cookTime: 25,
    servings: 3,
    stepsKk: [
      'Картопты қайнатыңыз.',
      'Сүт пен май қосып езіңіз.',
      'Тұздап, ыстық күйде беріңіз.'
    ],
    stepsRu: [
      'Отварите картофель.',
      'Разомните с молоком и маслом.',
      'Посолите и подавайте горячим.'
    ],
    stepsEn: [
      'Boil the potatoes.',
      'Mash with milk and butter.',
      'Season and serve hot.'
    ],
    cuisineKk: 'Гарнир',
    cuisineRu: 'Гарнир',
    cuisineEn: 'Side dish',
    rating: 4.7,
  ),
  _RecipeBlueprint(
    id: 'recipe-french-fries',
    nameKk: 'Фри картобы',
    nameRu: 'Картофель фри',
    nameEn: 'French Fries',
    descriptionKk: 'Сыртында қытырлақ, ішінде жұмсақ фри.',
    descriptionRu: 'Золотистый картофель фри с мягкой серединой.',
    descriptionEn: 'Golden fries with a fluffy center.',
    requiredIngredients: ['potato'],
    optionalIngredients: ['vegetable oil', 'salt'],
    displayMissingIngredients: ['vegetable oil', 'salt'],
    minimumRequiredMatches: 1,
    focusIngredients: ['potato'],
    focusBoost: 9,
    exactFocusBoost: 14,
    priority: 9,
    category: 'fast_food',
    cookTime: 25,
    servings: 2,
    stepsKk: [
      'Картопты жіңішке етіп тураңыз.',
      'Майға қуырыңыз.',
      'Тұз сеуіп ұсыныңыз.'
    ],
    stepsRu: [
      'Нарежьте картофель соломкой.',
      'Обжарьте в масле.',
      'Посолите и подавайте.'
    ],
    stepsEn: [
      'Cut the potatoes into strips.',
      'Fry in oil.',
      'Season with salt and serve.'
    ],
    cuisineKk: 'Фастфуд',
    cuisineRu: 'Фастфуд',
    cuisineEn: 'Fast food',
    rating: 4.6,
  ),
  _RecipeBlueprint(
    id: 'recipe-baked-potatoes',
    nameKk: 'Пеште пісірілген картоп',
    nameRu: 'Запеченный картофель',
    nameEn: 'Baked Potatoes',
    descriptionKk: 'Қарапайым әрі табиғи картоп рецепті.',
    descriptionRu: 'Простой и натуральный рецепт запеченного картофеля.',
    descriptionEn: 'A simple baked potato recipe.',
    requiredIngredients: ['potato'],
    optionalIngredients: ['olive oil', 'salt', 'black pepper'],
    displayMissingIngredients: ['olive oil', 'salt', 'black pepper'],
    minimumRequiredMatches: 1,
    focusIngredients: ['potato'],
    focusBoost: 8,
    exactFocusBoost: 12,
    priority: 8,
    category: 'side_dishes',
    cookTime: 45,
    servings: 2,
    stepsKk: [
      'Картопты бүтіндей немесе жартылап дайындаңыз.',
      'Май мен тұз жағыңыз.',
      'Пеште жұмсарғанша пісіріңіз.'
    ],
    stepsRu: [
      'Подготовьте картофель целиком или половинками.',
      'Смажьте маслом и посолите.',
      'Запекайте до мягкости.'
    ],
    stepsEn: [
      'Prepare the potatoes whole or halved.',
      'Brush with oil and season.',
      'Bake until tender.'
    ],
    cuisineKk: 'Гарнир',
    cuisineRu: 'Гарнир',
    cuisineEn: 'Side dish',
    rating: 4.5,
  ),
  _RecipeBlueprint(
    id: 'recipe-potato-casserole',
    nameKk: 'Картоп запеканкасы',
    nameRu: 'Картофельная запеканка',
    nameEn: 'Potato Casserole',
    descriptionKk: 'Картоптан жасалатын тойымды пеш тағамы.',
    descriptionRu: 'Сытная картофельная запеканка для духовки.',
    descriptionEn: 'A hearty oven-baked potato casserole.',
    requiredIngredients: ['potato'],
    optionalIngredients: ['cream', 'cheese', 'egg', 'salt'],
    displayMissingIngredients: ['cream', 'cheese', 'egg', 'salt'],
    minimumRequiredMatches: 1,
    focusIngredients: ['potato'],
    focusBoost: 6,
    exactFocusBoost: 10,
    priority: 6,
    category: 'side_dishes',
    cookTime: 50,
    servings: 4,
    stepsKk: [
      'Картопты жұқалап тураңыз.',
      'Кілегей мен ірімшікпен қабаттаңыз.',
      'Пеште қызарғанша пісіріңіз.'
    ],
    stepsRu: [
      'Нарежьте картофель тонкими ломтиками.',
      'Уложите слоями со сливками и сыром.',
      'Запекайте до румяной корочки.'
    ],
    stepsEn: [
      'Slice the potatoes thinly.',
      'Layer with cream and cheese.',
      'Bake until golden.'
    ],
    cuisineKk: 'Үй асханасы',
    cuisineRu: 'Домашняя кухня',
    cuisineEn: 'Homestyle',
    rating: 4.4,
  ),
  _RecipeBlueprint(
    id: 'recipe-roasted-potatoes',
    nameKk: 'Қуырылған картоп',
    nameRu: 'Запеченный картофель с травами',
    nameEn: 'Roasted Potatoes',
    descriptionKk: 'Хош иісті шөптермен қуырылған картоп.',
    descriptionRu: 'Запеченный картофель с ароматными травами.',
    descriptionEn: 'Roasted potatoes with fragrant herbs.',
    requiredIngredients: ['potato'],
    optionalIngredients: ['olive oil', 'garlic', 'herbs', 'salt'],
    displayMissingIngredients: ['olive oil', 'garlic', 'herbs', 'salt'],
    minimumRequiredMatches: 1,
    focusIngredients: ['potato'],
    focusBoost: 5,
    exactFocusBoost: 9,
    priority: 5,
    category: 'side_dishes',
    cookTime: 35,
    servings: 3,
    stepsKk: [
      'Картопты ірілеу тураңыз.',
      'Май мен шөптерге араластырыңыз.',
      'Пеште қуырып алыңыз.'
    ],
    stepsRu: [
      'Нарежьте картофель крупными кусочками.',
      'Смешайте с маслом и травами.',
      'Запеките до готовности.'
    ],
    stepsEn: [
      'Cut the potatoes into chunks.',
      'Toss with oil and herbs.',
      'Roast until tender.'
    ],
    cuisineKk: 'Гарнир',
    cuisineRu: 'Гарнир',
    cuisineEn: 'Side dish',
    rating: 4.3,
  ),
  _RecipeBlueprint(
    id: 'recipe-plov',
    nameKk: 'Палау',
    nameRu: 'Плов',
    nameEn: 'Plov',
    descriptionKk: 'Күріш, ет және сәбізге дәл келетін классикалық тағам.',
    descriptionRu:
        'Классический плов, идеально подходящий к рису, мясу и моркови.',
    descriptionEn: 'The strongest signature match for rice, meat, and carrot.',
    requiredIngredients: ['rice', 'meat', 'carrot'],
    optionalIngredients: ['onion', 'garlic', 'oil', 'salt', 'plov spices'],
    displayMissingIngredients: [
      'onion',
      'garlic',
      'oil',
      'salt',
      'plov spices',
    ],
    minimumRequiredMatches: 3,
    focusIngredients: ['rice', 'meat', 'carrot'],
    focusBoost: 24,
    exactFocusBoost: 34,
    priority: 22,
    category: 'traditional',
    cookTime: 55,
    servings: 5,
    stepsKk: [
      'Етті қуырып алыңыз.',
      'Пияз бен сәбізді қосыңыз.',
      'Күрішті салып, баяу отта пісіріңіз.'
    ],
    stepsRu: [
      'Обжарьте мясо.',
      'Добавьте лук и морковь.',
      'Засыпьте рис и готовьте на медленном огне.'
    ],
    stepsEn: [
      'Brown the meat.',
      'Add onion and carrot.',
      'Add the rice and cook gently until done.'
    ],
    cuisineKk: 'Қазақ асханасы',
    cuisineRu: 'Казахская кухня',
    cuisineEn: 'Kazakh cuisine',
    rating: 4.9,
  ),
  _RecipeBlueprint(
    id: 'recipe-fried-rice-meat',
    nameKk: 'Ет қосылған қуырылған күріш',
    nameRu: 'Жареный рис с мясом',
    nameEn: 'Fried Rice with Meat',
    descriptionKk:
        'Күріш, ет және сәбізге жақсы сәйкес келетін жылдам таба тағамы.',
    descriptionRu: 'Быстрое блюдо на сковороде из риса, мяса и моркови.',
    descriptionEn: 'A fast pan-fried rice dish with meat and carrot.',
    requiredIngredients: ['rice', 'meat'],
    optionalIngredients: ['carrot', 'onion', 'garlic', 'vegetable oil'],
    displayMissingIngredients: ['onion', 'garlic', 'vegetable oil'],
    minimumRequiredMatches: 2,
    focusIngredients: ['rice', 'meat', 'carrot'],
    focusBoost: 18,
    exactFocusBoost: 22,
    priority: 14,
    category: 'fast_food',
    cookTime: 25,
    servings: 3,
    stepsKk: [
      'Етті табада қуырыңыз.',
      'Сәбіз бен пияз қосыңыз.',
      'Күрішпен араластырып қуырып алыңыз.'
    ],
    stepsRu: [
      'Обжарьте мясо на сковороде.',
      'Добавьте морковь и лук.',
      'Смешайте с рисом и быстро обжарьте.'
    ],
    stepsEn: [
      'Cook the meat in a pan.',
      'Add carrot and onion.',
      'Stir-fry with rice.'
    ],
    cuisineKk: 'Азия стилі',
    cuisineRu: 'Азиатский стиль',
    cuisineEn: 'Asian style',
    rating: 4.7,
  ),
  _RecipeBlueprint(
    id: 'recipe-beef-rice-bowl',
    nameKk: 'Ет қосылған күріш',
    nameRu: 'Рис с мясом',
    nameEn: 'Rice with Meat',
    descriptionKk: 'Күріш пен етке арналған қарапайым үй нұсқасы.',
    descriptionRu: 'Простое домашнее блюдо на основе риса и мяса.',
    descriptionEn: 'A simple home-style rice and meat dish.',
    requiredIngredients: ['rice', 'meat'],
    optionalIngredients: ['carrot', 'onion', 'egg'],
    displayMissingIngredients: ['onion', 'egg'],
    minimumRequiredMatches: 2,
    focusIngredients: ['rice', 'meat', 'carrot'],
    focusBoost: 12,
    exactFocusBoost: 16,
    priority: 10,
    category: 'bowls',
    cookTime: 20,
    servings: 2,
    stepsKk: [
      'Күрішті дайындаңыз.',
      'Етті бөлек қуырыңыз.',
      'Барлығын боулға жинап беріңіз.'
    ],
    stepsRu: [
      'Приготовьте рис.',
      'Отдельно обжарьте мясо.',
      'Соберите все в боул и подавайте.'
    ],
    stepsEn: [
      'Cook the rice.',
      'Brown the meat separately.',
      'Assemble everything in a bowl.'
    ],
    cuisineKk: 'Боул',
    cuisineRu: 'Боул',
    cuisineEn: 'Bowl',
    rating: 4.6,
  ),
  _RecipeBlueprint(
    id: 'recipe-meat-rice-casserole',
    nameKk: 'Ет, сәбіз және күріш',
    nameRu: 'Мясо с морковью и рисом',
    nameEn: 'Meat with Carrot and Rice',
    descriptionKk: 'Ет, сәбіз және күріштен жасалатын тойымды ыстық тағам.',
    descriptionRu: 'Сытное горячее блюдо из мяса, моркови и риса.',
    descriptionEn: 'A hearty hot dish made with meat, carrot, and rice.',
    requiredIngredients: ['rice', 'meat'],
    optionalIngredients: ['carrot', 'onion', 'egg', 'cheese'],
    displayMissingIngredients: ['onion', 'egg', 'cheese'],
    minimumRequiredMatches: 2,
    focusIngredients: ['rice', 'meat', 'carrot'],
    focusBoost: 10,
    exactFocusBoost: 14,
    priority: 8,
    category: 'homestyle',
    cookTime: 45,
    servings: 4,
    stepsKk: [
      'Күріш пен етті дайындаңыз.',
      'Қоспаны формаға салыңыз.',
      'Пеште пісіріп алыңыз.'
    ],
    stepsRu: [
      'Подготовьте рис и мясо.',
      'Переложите смесь в форму.',
      'Запекайте до готовности.'
    ],
    stepsEn: [
      'Prepare the rice and meat.',
      'Transfer the mixture to a baking dish.',
      'Bake until set.'
    ],
    cuisineKk: 'Үй асханасы',
    cuisineRu: 'Домашняя кухня',
    cuisineEn: 'Homestyle',
    rating: 4.4,
  ),
  _RecipeBlueprint(
    id: 'recipe-orange-smoothie',
    nameKk: 'Апельсин смузиі',
    nameRu: 'Апельсиновый смузи',
    nameEn: 'Orange Smoothie',
    descriptionKk: 'Апельсинге негізделген сергітетін смузи.',
    descriptionRu: 'Освежающий смузи на основе апельсина.',
    descriptionEn: 'A refreshing smoothie built around orange.',
    requiredIngredients: ['orange'],
    optionalIngredients: ['banana', 'yogurt', 'honey'],
    displayMissingIngredients: ['banana', 'yogurt', 'honey'],
    minimumRequiredMatches: 1,
    focusIngredients: ['orange'],
    focusBoost: 16,
    exactFocusBoost: 20,
    priority: 16,
    category: 'breakfast',
    cookTime: 5,
    servings: 1,
    stepsKk: [
      'Апельсинді аршып дайындаңыз.',
      'Банан мен йогурт қосып блендерге салыңыз.',
      'Балмен дәмін реттеп, бірден беріңіз.'
    ],
    stepsRu: [
      'Подготовьте апельсин.',
      'Добавьте банан и йогурт в блендер.',
      'Отрегулируйте вкус медом и подавайте сразу.'
    ],
    stepsEn: [
      'Prepare the orange.',
      'Blend it with banana and yogurt.',
      'Sweeten with honey and serve right away.'
    ],
    cuisineKk: 'Таңғы ас',
    cuisineRu: 'Завтрак',
    cuisineEn: 'Breakfast',
    rating: 4.8,
  ),
  _RecipeBlueprint(
    id: 'recipe-fruit-salad',
    nameKk: 'Жеміс салаты',
    nameRu: 'Фруктовый салат',
    nameEn: 'Fruit Salad',
    descriptionKk: 'Апельсин қосып жасалатын жеңіл жеміс десерті.',
    descriptionRu: 'Легкий фруктовый десерт с апельсином.',
    descriptionEn: 'A light fruit dessert with orange.',
    requiredIngredients: ['orange'],
    optionalIngredients: ['apple', 'kiwi', 'berries'],
    displayMissingIngredients: ['apple', 'kiwi', 'berries'],
    minimumRequiredMatches: 1,
    focusIngredients: ['orange'],
    focusBoost: 14,
    exactFocusBoost: 18,
    priority: 14,
    category: 'desserts',
    cookTime: 10,
    servings: 2,
    stepsKk: [
      'Апельсинді және басқа жемістерді тураңыз.',
      'Барлығын араластырыңыз.',
      'Салқын күйде ұсыныңыз.'
    ],
    stepsRu: [
      'Нарежьте апельсин и остальные фрукты.',
      'Смешайте все вместе.',
      'Подавайте охлажденным.'
    ],
    stepsEn: [
      'Slice the orange and the other fruit.',
      'Mix everything together.',
      'Serve chilled.'
    ],
    cuisineKk: 'Десерт',
    cuisineRu: 'Десерт',
    cuisineEn: 'Dessert',
    rating: 4.7,
  ),
  _RecipeBlueprint(
    id: 'recipe-orange-juice',
    nameKk: 'Жаңа апельсин шырыны',
    nameRu: 'Свежий апельсиновый сок',
    nameEn: 'Fresh Orange Juice',
    descriptionKk: 'Тек апельсинмен де жасауға болатын ең тікелей нұсқа.',
    descriptionRu:
        'Самый прямой рецепт, который можно сделать только из апельсина.',
    descriptionEn: 'The most direct recipe you can make from orange alone.',
    requiredIngredients: ['orange'],
    optionalIngredients: ['water'],
    displayMissingIngredients: [],
    minimumRequiredMatches: 1,
    focusIngredients: ['orange'],
    focusBoost: 15,
    exactFocusBoost: 22,
    priority: 12,
    category: 'drinks',
    cookTime: 5,
    servings: 1,
    stepsKk: [
      'Апельсинді сығып шырынын алыңыз.',
      'Қаласаңыз аздап су қосыңыз.',
      'Суық күйде ішіңіз.'
    ],
    stepsRu: [
      'Выжмите сок из апельсина.',
      'При желании добавьте немного воды.',
      'Подавайте холодным.'
    ],
    stepsEn: [
      'Juice the orange.',
      'Add a little water if desired.',
      'Serve cold.'
    ],
    cuisineKk: 'Сусын',
    cuisineRu: 'Напиток',
    cuisineEn: 'Drink',
    rating: 4.6,
  ),
  _RecipeBlueprint(
    id: 'recipe-orange-dessert',
    nameKk: 'Апельсин десерті',
    nameRu: 'Апельсиновый десерт',
    nameEn: 'Orange Dessert',
    descriptionKk: 'Апельсин дәмі басым жеңіл тәтті тағам.',
    descriptionRu: 'Легкий десерт с ярким апельсиновым вкусом.',
    descriptionEn: 'A light dessert with a bright orange flavor.',
    requiredIngredients: ['orange'],
    optionalIngredients: ['sugar', 'butter', 'flour', 'egg'],
    displayMissingIngredients: ['sugar', 'butter', 'flour', 'egg'],
    minimumRequiredMatches: 1,
    focusIngredients: ['orange'],
    focusBoost: 11,
    exactFocusBoost: 14,
    priority: 10,
    category: 'desserts',
    cookTime: 30,
    servings: 4,
    stepsKk: [
      'Апельсинді дайындаңыз.',
      'Қант пен қамыр негізін араластырыңыз.',
      'Пеште пісіріп, суытып беріңіз.'
    ],
    stepsRu: [
      'Подготовьте апельсин.',
      'Смешайте с сахаром и тестовой основой.',
      'Запеките и подавайте остывшим.'
    ],
    stepsEn: [
      'Prepare the orange.',
      'Mix with sugar and a simple batter.',
      'Bake and serve cooled.'
    ],
    cuisineKk: 'Десерт',
    cuisineRu: 'Десерт',
    cuisineEn: 'Dessert',
    rating: 4.5,
  ),
];
