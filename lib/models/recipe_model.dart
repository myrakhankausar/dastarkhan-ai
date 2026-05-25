import 'package:cloud_firestore/cloud_firestore.dart';

class RecipeModel {
  final String id;
  final String ownerId;
  final String title;
  final String titleRu;
  final String titleEn;
  final String description;
  final String descriptionRu;
  final String descriptionEn;
  final List<String> ingredients;
  final List<String> ingredientsRu;
  final List<String> ingredientsEn;
  final List<String> recognizedIngredients;
  final List<String> recognizedIngredientsRu;
  final List<String> recognizedIngredientsEn;
  final List<String> steps;
  final List<String> stepsRu;
  final List<String> stepsEn;
  final int cookingTimeMinutes;
  final int servings;
  final double rating;
  final bool isFavorite;
  final String? imageUrl;
  final String? scanImageUrl;
  final List<String>? missingIngredients;
  final List<String>? missingIngredientsRu;
  final List<String>? missingIngredientsEn;
  final String language;
  final String category;
  final String cuisine;
  final String cuisineRu;
  final String cuisineEn;
  final String difficulty;
  final String difficultyRu;
  final String difficultyEn;
  final String? nutritionSummary;
  final String? nutritionSummaryRu;
  final String? nutritionSummaryEn;
  final String? partnerReferralUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RecipeModel({
    required this.id,
    this.ownerId = '',
    required this.title,
    required this.titleRu,
    String? titleEn,
    this.description = '',
    String? descriptionRu,
    String? descriptionEn,
    required this.ingredients,
    List<String>? ingredientsRu,
    List<String>? ingredientsEn,
    this.recognizedIngredients = const [],
    List<String>? recognizedIngredientsRu,
    List<String>? recognizedIngredientsEn,
    required this.steps,
    List<String>? stepsRu,
    List<String>? stepsEn,
    required this.cookingTimeMinutes,
    required this.servings,
    this.rating = 0.0,
    this.isFavorite = false,
    this.imageUrl,
    this.scanImageUrl,
    this.missingIngredients,
    List<String>? missingIngredientsRu,
    List<String>? missingIngredientsEn,
    this.language = 'kk',
    this.category = 'all',
    this.cuisine = 'Kazakh',
    String? cuisineRu,
    String? cuisineEn,
    this.difficulty = 'Easy',
    String? difficultyRu,
    String? difficultyEn,
    this.nutritionSummary,
    this.nutritionSummaryRu,
    this.nutritionSummaryEn,
    this.partnerReferralUrl,
    required this.createdAt,
    DateTime? updatedAt,
  })  : titleEn = titleEn ?? titleRu,
        descriptionRu = descriptionRu ?? description,
        descriptionEn = descriptionEn ?? descriptionRu ?? description,
        ingredientsRu = ingredientsRu ?? ingredients,
        ingredientsEn = ingredientsEn ?? ingredientsRu ?? ingredients,
        recognizedIngredientsRu =
            recognizedIngredientsRu ?? recognizedIngredients,
        recognizedIngredientsEn = recognizedIngredientsEn ??
            recognizedIngredientsRu ??
            recognizedIngredients,
        stepsRu = stepsRu ?? steps,
        stepsEn = stepsEn ?? stepsRu ?? steps,
        missingIngredientsRu = missingIngredientsRu ?? missingIngredients,
        missingIngredientsEn =
            missingIngredientsEn ?? missingIngredientsRu ?? missingIngredients,
        cuisineRu = cuisineRu ?? cuisine,
        cuisineEn = cuisineEn ?? cuisineRu ?? cuisine,
        difficultyRu = difficultyRu ?? difficulty,
        difficultyEn = difficultyEn ?? difficultyRu ?? difficulty,
        updatedAt = updatedAt ?? createdAt;

  factory RecipeModel.fromMap(Map<String, dynamic> map, String id) {
    return RecipeModel(
      id: id,
      ownerId: (map['ownerId'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      titleRu: (map['titleRu'] ?? map['title'] ?? '').toString(),
      titleEn:
          (map['titleEn'] ?? map['titleRu'] ?? map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      descriptionRu:
          (map['descriptionRu'] ?? map['description'] ?? '').toString(),
      descriptionEn: (map['descriptionEn'] ??
              map['descriptionRu'] ??
              map['description'] ??
              '')
          .toString(),
      ingredients: List<String>.from(map['ingredients'] ?? const []),
      ingredientsRu: List<String>.from(
          map['ingredientsRu'] ?? map['ingredients'] ?? const []),
      ingredientsEn: List<String>.from(
        map['ingredientsEn'] ??
            map['ingredientsRu'] ??
            map['ingredients'] ??
            const [],
      ),
      recognizedIngredients: List<String>.from(
        map['recognizedIngredients'] ?? const [],
      ),
      recognizedIngredientsRu: List<String>.from(
        map['recognizedIngredientsRu'] ??
            map['recognizedIngredients'] ??
            const [],
      ),
      recognizedIngredientsEn: List<String>.from(
        map['recognizedIngredientsEn'] ??
            map['recognizedIngredientsRu'] ??
            map['recognizedIngredients'] ??
            const [],
      ),
      steps: List<String>.from(map['steps'] ?? const []),
      stepsRu: List<String>.from(map['stepsRu'] ?? map['steps'] ?? const []),
      stepsEn: List<String>.from(
        map['stepsEn'] ?? map['stepsRu'] ?? map['steps'] ?? const [],
      ),
      cookingTimeMinutes: (map['cookingTimeMinutes'] ?? 30) as int,
      servings: (map['servings'] ?? 4) as int,
      rating: ((map['rating'] ?? 0.0) as num).toDouble(),
      isFavorite: map['isFavorite'] == true,
      imageUrl: map['imageUrl']?.toString(),
      scanImageUrl: map['scanImageUrl']?.toString(),
      missingIngredients: map['missingIngredients'] != null
          ? List<String>.from(map['missingIngredients'])
          : null,
      missingIngredientsRu: map['missingIngredientsRu'] != null
          ? List<String>.from(map['missingIngredientsRu'])
          : (map['missingIngredients'] != null
              ? List<String>.from(map['missingIngredients'])
              : null),
      missingIngredientsEn: map['missingIngredientsEn'] != null
          ? List<String>.from(map['missingIngredientsEn'])
          : (map['missingIngredientsRu'] != null
              ? List<String>.from(map['missingIngredientsRu'])
              : (map['missingIngredients'] != null
                  ? List<String>.from(map['missingIngredients'])
                  : null)),
      language: (map['language'] ?? 'kk').toString(),
      category: (map['category'] ?? 'all').toString(),
      cuisine: (map['cuisine'] ?? 'Kazakh').toString(),
      cuisineRu: (map['cuisineRu'] ?? map['cuisine'] ?? 'Kazakh').toString(),
      cuisineEn:
          (map['cuisineEn'] ?? map['cuisineRu'] ?? map['cuisine'] ?? 'Kazakh')
              .toString(),
      difficulty: (map['difficulty'] ?? 'Easy').toString(),
      difficultyRu:
          (map['difficultyRu'] ?? map['difficulty'] ?? 'Easy').toString(),
      difficultyEn: (map['difficultyEn'] ??
              map['difficultyRu'] ??
              map['difficulty'] ??
              'Easy')
          .toString(),
      nutritionSummary: map['nutritionSummary']?.toString(),
      nutritionSummaryRu: map['nutritionSummaryRu']?.toString() ??
          map['nutritionSummary']?.toString(),
      nutritionSummaryEn: map['nutritionSummaryEn']?.toString() ??
          map['nutritionSummaryRu']?.toString() ??
          map['nutritionSummary']?.toString(),
      partnerReferralUrl: map['partnerReferralUrl']?.toString(),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(map['updatedAt']) ??
          _parseDate(map['createdAt']) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'title': title,
      'titleRu': titleRu,
      'titleEn': titleEn,
      'description': description,
      'descriptionRu': descriptionRu,
      'descriptionEn': descriptionEn,
      'ingredients': ingredients,
      'ingredientsRu': ingredientsRu,
      'ingredientsEn': ingredientsEn,
      'recognizedIngredients': recognizedIngredients,
      'recognizedIngredientsRu': recognizedIngredientsRu,
      'recognizedIngredientsEn': recognizedIngredientsEn,
      'steps': steps,
      'stepsRu': stepsRu,
      'stepsEn': stepsEn,
      'cookingTimeMinutes': cookingTimeMinutes,
      'servings': servings,
      'rating': rating,
      'isFavorite': isFavorite,
      'imageUrl': imageUrl,
      'scanImageUrl': scanImageUrl,
      'missingIngredients': missingIngredients,
      'missingIngredientsRu': missingIngredientsRu,
      'missingIngredientsEn': missingIngredientsEn,
      'language': language,
      'category': category,
      'cuisine': cuisine,
      'cuisineRu': cuisineRu,
      'cuisineEn': cuisineEn,
      'difficulty': difficulty,
      'difficultyRu': difficultyRu,
      'difficultyEn': difficultyEn,
      'nutritionSummary': nutritionSummary,
      'nutritionSummaryRu': nutritionSummaryRu,
      'nutritionSummaryEn': nutritionSummaryEn,
      'partnerReferralUrl': partnerReferralUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  RecipeModel copyWith({
    String? id,
    String? ownerId,
    String? title,
    String? titleRu,
    String? titleEn,
    String? description,
    String? descriptionRu,
    String? descriptionEn,
    List<String>? ingredients,
    List<String>? ingredientsRu,
    List<String>? ingredientsEn,
    List<String>? recognizedIngredients,
    List<String>? recognizedIngredientsRu,
    List<String>? recognizedIngredientsEn,
    List<String>? steps,
    List<String>? stepsRu,
    List<String>? stepsEn,
    int? cookingTimeMinutes,
    int? servings,
    double? rating,
    bool? isFavorite,
    String? imageUrl,
    String? scanImageUrl,
    List<String>? missingIngredients,
    List<String>? missingIngredientsRu,
    List<String>? missingIngredientsEn,
    String? language,
    String? category,
    String? cuisine,
    String? cuisineRu,
    String? cuisineEn,
    String? difficulty,
    String? difficultyRu,
    String? difficultyEn,
    String? nutritionSummary,
    String? nutritionSummaryRu,
    String? nutritionSummaryEn,
    String? partnerReferralUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      titleRu: titleRu ?? this.titleRu,
      titleEn: titleEn ?? this.titleEn,
      description: description ?? this.description,
      descriptionRu: descriptionRu ?? this.descriptionRu,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      ingredients: ingredients ?? this.ingredients,
      ingredientsRu: ingredientsRu ?? this.ingredientsRu,
      ingredientsEn: ingredientsEn ?? this.ingredientsEn,
      recognizedIngredients:
          recognizedIngredients ?? this.recognizedIngredients,
      recognizedIngredientsRu:
          recognizedIngredientsRu ?? this.recognizedIngredientsRu,
      recognizedIngredientsEn:
          recognizedIngredientsEn ?? this.recognizedIngredientsEn,
      steps: steps ?? this.steps,
      stepsRu: stepsRu ?? this.stepsRu,
      stepsEn: stepsEn ?? this.stepsEn,
      cookingTimeMinutes: cookingTimeMinutes ?? this.cookingTimeMinutes,
      servings: servings ?? this.servings,
      rating: rating ?? this.rating,
      isFavorite: isFavorite ?? this.isFavorite,
      imageUrl: imageUrl ?? this.imageUrl,
      scanImageUrl: scanImageUrl ?? this.scanImageUrl,
      missingIngredients: missingIngredients ?? this.missingIngredients,
      missingIngredientsRu: missingIngredientsRu ?? this.missingIngredientsRu,
      missingIngredientsEn: missingIngredientsEn ?? this.missingIngredientsEn,
      language: language ?? this.language,
      category: category ?? this.category,
      cuisine: cuisine ?? this.cuisine,
      cuisineRu: cuisineRu ?? this.cuisineRu,
      cuisineEn: cuisineEn ?? this.cuisineEn,
      difficulty: difficulty ?? this.difficulty,
      difficultyRu: difficultyRu ?? this.difficultyRu,
      difficultyEn: difficultyEn ?? this.difficultyEn,
      nutritionSummary: nutritionSummary ?? this.nutritionSummary,
      nutritionSummaryRu: nutritionSummaryRu ?? this.nutritionSummaryRu,
      nutritionSummaryEn: nutritionSummaryEn ?? this.nutritionSummaryEn,
      partnerReferralUrl: partnerReferralUrl ?? this.partnerReferralUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  String localizedTitle(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return titleRu;
      case 'en':
        return titleEn;
      default:
        return title;
    }
  }

  String localizedDescription(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return descriptionRu;
      case 'en':
        return descriptionEn;
      default:
        return description;
    }
  }

  List<String> localizedIngredients(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return ingredientsRu;
      case 'en':
        return ingredientsEn;
      default:
        return ingredients;
    }
  }

  List<String> localizedRecognizedIngredients(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return recognizedIngredientsRu;
      case 'en':
        return recognizedIngredientsEn;
      default:
        return recognizedIngredients;
    }
  }

  List<String> localizedSteps(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return stepsRu;
      case 'en':
        return stepsEn;
      default:
        return steps;
    }
  }

  List<String>? localizedMissingIngredients(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return missingIngredientsRu;
      case 'en':
        return missingIngredientsEn;
      default:
        return missingIngredients;
    }
  }

  String localizedCuisine(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return cuisineRu;
      case 'en':
        return cuisineEn;
      default:
        return cuisine;
    }
  }

  String localizedNutritionSummary(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return nutritionSummaryRu ?? nutritionSummary ?? '';
      case 'en':
        return nutritionSummaryEn ??
            nutritionSummaryRu ??
            nutritionSummary ??
            '';
      default:
        return nutritionSummary ?? '';
    }
  }

  String get displayTitle => localizedTitle(language);
  String get cookingTimeDisplay => '$cookingTimeMinutes мин';
  String get servingsDisplay => '$servings адам';

  String localizedCookingTimeDisplay(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return '$cookingTimeMinutes мин';
      case 'en':
        return '$cookingTimeMinutes min';
      default:
        return '$cookingTimeMinutes мин';
    }
  }

  String localizedServingsDisplay(String preferredLanguage) {
    switch (preferredLanguage) {
      case 'ru':
        return '$servings порц.';
      case 'en':
        return '$servings servings';
      default:
        return '$servings адам';
    }
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
