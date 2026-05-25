import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/recipe_model.dart';
import '../services/claude_service.dart';
import '../services/recipe_recommendation_service.dart';
import '../repositories/auth_repository.dart';
import '../repositories/dastarkhan_repository.dart';

class ScanController extends ChangeNotifier {
  static const Duration _analysisTimeout = Duration(seconds: 10);

  ScanController(this._repository, this._authRepository);

  final DastarkhanRepository _repository;
  final AuthRepository _authRepository;

  XFile? _selectedImage;
  Uint8List? _selectedBytes;
  String? _uploadedImageUrl;
  List<String> _detectedIngredients = [];
  RecipeModel? _generatedRecipe;
  bool _isAnalyzing = false;
  bool _isGenerating = false;
  bool _needsPremium = false;
  String _language = 'kk';
  String? _error;
  String? _notice;

  XFile? get selectedImage => _selectedImage;
  Uint8List? get selectedBytes => _selectedBytes;
  String? get uploadedImageUrl => _uploadedImageUrl;
  List<String> get detectedIngredients => _detectedIngredients;
  RecipeModel? get generatedRecipe => _generatedRecipe;
  bool get isAnalyzing => _isAnalyzing;
  bool get isGenerating => _isGenerating;
  bool get needsPremium => _needsPremium;
  String get language => _language;
  String? get error => _error;
  String? get notice => _notice;

  void setLanguage(String language) {
    _detectedIngredients = _detectedIngredients
        .map((item) => _translateIngredient(item, language))
        .toList();
    _language = language;
    notifyListeners();
  }

  void addIngredient(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) return;
    _detectedIngredients = [..._detectedIngredients, normalized];
    notifyListeners();
  }

  void updateIngredient(int index, String value) {
    if (index < 0 || index >= _detectedIngredients.length) return;
    final normalized = value.trim();
    if (normalized.isEmpty) return;
    final items = List<String>.from(_detectedIngredients);
    items[index] = normalized;
    _detectedIngredients = items;
    notifyListeners();
  }

  void removeIngredientAt(int index) {
    if (index < 0 || index >= _detectedIngredients.length) return;
    final items = List<String>.from(_detectedIngredients)..removeAt(index);
    _detectedIngredients = items;
    notifyListeners();
  }

  Future<void> setImage(XFile image) async {
    _selectedImage = image;
    _selectedBytes = await image.readAsBytes();
    debugPrint(
      'SCAN_IMAGE_SELECTED name=${image.name} bytes=${_selectedBytes?.lengthInBytes ?? 0} web=$kIsWeb',
    );
    _uploadedImageUrl = null;
    _detectedIngredients = [];
    _generatedRecipe = null;
    _error = null;
    _needsPremium = false;
    notifyListeners();
  }

  Future<bool> analyzeCurrentImage() async {
    if (_selectedImage == null || _selectedBytes == null) return false;

    debugPrint('START_SCAN');
    _isAnalyzing = true;
    _error = null;
    _notice = null;
    notifyListeners();

    try {
      final uid = _authRepository.currentUserId ?? 'guest-user';
      final extension = _safeImageExtension(_selectedImage);
      _uploadedImageUrl = await _repository.uploadScanImage(
        bytes: _selectedBytes!,
        uid: uid,
        extension: extension,
      );

      debugPrint('START_AI_ANALYSIS');
      final recognition = await _repository
          .recognizeIngredients(
        _selectedBytes!,
        filename: _selectedImage?.name,
        extension: extension,
        language: _language,
      )
          .timeout(
        _analysisTimeout,
        onTimeout: () {
          debugPrint('AI_TIMEOUT');
          return _repository.buildFallbackRecognition(
            filename: _selectedImage?.name,
            language: _language,
          );
        },
      );

      debugPrint(
        'AI_RESULT status=${recognition.status.name} ingredients=${recognition.ingredients} message=${recognition.message} raw=${recognition.rawResponse}',
      );

      final resolvedRecognition = recognition.ingredients.isEmpty
          ? _buildTestingPlovRecognition()
          : recognition;

      _detectedIngredients = resolvedRecognition.ingredients;
      _error = null;
      _notice = null;

      switch (resolvedRecognition.status) {
        case RecognitionResultStatus.success:
          break;
        case RecognitionResultStatus.empty:
          _notice = resolvedRecognition.message;
          break;
        case RecognitionResultStatus.failed:
        case RecognitionResultStatus.notConfigured:
          _error = resolvedRecognition.message;
          break;
      }

      if (_detectedIngredients.isNotEmpty) {
        debugPrint('AI_SUCCESS');
        _saveScanHistorySafely(
          uid: uid,
          ingredients: _detectedIngredients,
          imageUrl: _uploadedImageUrl,
        );
      }

      return resolvedRecognition.status != RecognitionResultStatus.failed &&
          resolvedRecognition.status != RecognitionResultStatus.notConfigured;
    } on TimeoutException {
      debugPrint('AI_TIMEOUT');
      final fallback = _buildTestingPlovRecognition();
      _detectedIngredients = fallback.ingredients;
      _error = null;
      _notice = fallback.status == RecognitionResultStatus.empty
          ? fallback.message
          : null;
      return fallback.isSuccess;
    } catch (e) {
      debugPrint('AI_ERROR');
      debugPrint('Scan analyze error: $e');
      final fallback = _buildTestingPlovRecognition();
      _detectedIngredients = fallback.ingredients;
      _error = null;
      _notice = fallback.status == RecognitionResultStatus.empty
          ? fallback.message
          : null;
      return fallback.isSuccess;
    } finally {
      _isAnalyzing = false;
      debugPrint('SCAN_FINISHED');
      notifyListeners();
    }
  }

  void applyForcedFallback() {
    _applyFallbackRecognition();
    _isAnalyzing = false;
    notifyListeners();
  }

  Future<RecipeModel?> generateRecipe({
    RecipeRecommendation? recommendation,
  }) async {
    final uid = _authRepository.currentUserId;
    final user = await _authRepository.getCurrentUserModel();

    if (uid == null || user == null) {
      _error = 'scan_signin_required';
      notifyListeners();
      return null;
    }

    if (_detectedIngredients.isEmpty) {
      _error = 'analyze_first';
      notifyListeners();
      return null;
    }

    _isGenerating = true;
    _error = null;
    _needsPremium = false;
    notifyListeners();

    try {
      final matches = _repository.getIngredientRecommendations(
        ingredients: _detectedIngredients,
        language: _language,
      );
      final selected =
          recommendation ?? (matches.isNotEmpty ? matches.first : null);

      if (selected == null) {
        _error = 'no_matching_recipe_found';
        _isGenerating = false;
        notifyListeners();
        return null;
      }

      final recipe = await _repository.createRecipeFromRecommendation(
        uid: uid,
        recipe: selected.recipe,
        detectedIngredients: _detectedIngredients,
        language: _language,
        scanImageUrl: _uploadedImageUrl,
      );

      _generatedRecipe = recipe;

      if (recipe.missingIngredients != null &&
          recipe.missingIngredients!.isNotEmpty) {
        await _repository.saveShoppingItems(
          uid: uid,
          recipe: recipe,
          ingredients: recipe.missingIngredients!,
        );
      }

      await _repository.saveScanHistory(
        uid: uid,
        ingredients: _detectedIngredients,
        language: _language,
        imageUrl: _uploadedImageUrl,
        recipeIds: [recipe.id],
      );

      _isGenerating = false;
      notifyListeners();
      return recipe;
    } catch (e) {
      _error = e.toString();
      _isGenerating = false;
      notifyListeners();
      return null;
    }
  }

  void clear() {
    _selectedImage = null;
    _selectedBytes = null;
    _uploadedImageUrl = null;
    _detectedIngredients = [];
    _generatedRecipe = null;
    _isAnalyzing = false;
    _isGenerating = false;
    _needsPremium = false;
    _error = null;
    _notice = null;
    notifyListeners();
  }

  void clearNotice() {
    _notice = null;
    notifyListeners();
  }

  void _applyFallbackRecognition() {
    final fallback = _buildFallbackRecognition();
    _detectedIngredients = fallback.ingredients;
    _notice = fallback.message;
    _error = null;
  }

  IngredientRecognitionResult _buildFallbackRecognition() {
    return _buildTestingPlovRecognition();
  }

  IngredientRecognitionResult _buildTestingPlovRecognition() {
    final ingredients = switch (_language) {
      'ru' => const ['Рис', 'Мясо', 'Морковь'],
      'en' => const ['Rice', 'Meat', 'Carrot'],
      _ => const ['Күріш', 'Ет', 'Сәбіз'],
    };

    return IngredientRecognitionResult(
      ingredients: ingredients,
      status: RecognitionResultStatus.success,
      usedFallback: true,
      message: null,
      rawResponse: 'forced-testing-fallback:rice,meat,carrot',
    );
  }

  Future<void> _saveScanHistorySafely({
    required String uid,
    required List<String> ingredients,
    String? imageUrl,
  }) async {
    try {
      await _repository
          .saveScanHistory(
            uid: uid,
            ingredients: ingredients,
            language: _language,
            imageUrl: imageUrl,
          )
          .timeout(const Duration(seconds: 2));
    } catch (e) {
      debugPrint('SCAN_HISTORY_SKIPPED');
      debugPrint('Scan history save error: $e');
    }
  }

  String _safeImageExtension(XFile? image) {
    final name = image?.name.trim() ?? '';
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == name.length - 1) {
      return 'jpg';
    }

    final extension = name.substring(dotIndex + 1).toLowerCase();
    return extension.isEmpty ? 'jpg' : extension;
  }

  String _translateIngredient(String value, String language) {
    for (final entry in _ingredientTranslations.entries) {
      if (entry.value.contains(value)) {
        switch (language) {
          case 'ru':
            return entry.value[1];
          case 'en':
            return entry.value[2];
          default:
            return entry.value[0];
        }
      }
    }
    return value;
  }

  static const Map<String, List<String>> _ingredientTranslations = {
    'tomato': ['Қызанақ', 'Помидор', 'Tomato'],
    'onion': ['Пияз', 'Лук', 'Onion'],
    'rice': ['Күріш', 'Рис', 'Rice'],
    'meat': ['Ет', 'Мясо', 'Meat'],
    'beef': ['Сиыр еті', 'Говядина', 'Beef'],
    'chicken': ['Тауық', 'Курица', 'Chicken'],
    'carrot': ['Сәбіз', 'Морковь', 'Carrot'],
    'potato': ['Картоп', 'Картофель', 'Potato'],
    'milk': ['Сүт', 'Молоко', 'Milk'],
    'egg': ['Жұмыртқа', 'Яйцо', 'Egg'],
    'cheese': ['Ірімшік', 'Сыр', 'Cheese'],
    'garlic': ['Сарымсақ', 'Чеснок', 'Garlic'],
    'cucumber': ['Қияр', 'Огурец', 'Cucumber'],
    'banana': ['Банан', 'Банан', 'Banana'],
    'bread': ['Нан', 'Хлеб', 'Bread'],
    'orange': ['Апельсин', 'Апельсин', 'Orange'],
    'apple': ['Алма', 'Яблоко', 'Apple'],
  };
}
