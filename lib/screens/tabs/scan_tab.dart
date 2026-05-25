import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/claude_service.dart';
import '../../services/auth_service.dart';
import '../../services/recipe_recommendation_service.dart';
import '../../services/recipe_service.dart';
import '../../utils/app_theme.dart';
import '../recipe_detail_screen.dart';

class ScanTab extends StatefulWidget {
  const ScanTab({super.key});

  @override
  State<ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<ScanTab> {
  final _claudeService = ClaudeAIService();
  final _authService = AuthService();
  final _recipeService = RecipeService();
  final _recommendationService = const RecipeRecommendationService();
  final _imagePicker = ImagePicker();

  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  List<String> _detectedIngredients = [];
  bool _isScanning = false;
  bool _isGenerating = false;
  String _language = 'kk';

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked =
          await _imagePicker.pickImage(source: source, imageQuality: 80);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      setState(() {
        _selectedImage = picked;
        _selectedImageBytes = bytes;
        _detectedIngredients = [];
      });
      await _scanImage();
    } catch (e) {
      _showError('Сурет таңдау қатесі: $e');
    }
  }

  Future<void> _scanImage() async {
    if (_selectedImageBytes == null) return;
    setState(() => _isScanning = true);
    try {
      final recognition = await _claudeService.recognizeIngredients(
        _selectedImageBytes!,
        filename: _selectedImage?.name,
        extension: _safeImageExtension(_selectedImage),
        language: _language,
      );
      setState(() => _detectedIngredients = recognition.ingredients);
    } catch (e) {
      _showError('Өнімдерді анықтау қатесі: API кілтін тексеріңіз');
      setState(() => _detectedIngredients = []);
    } finally {
      setState(() => _isScanning = false);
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

  Future<void> _generateRecipe() async {
    if (_detectedIngredients.isEmpty) {
      _showError('Алдымен өнімдерді анықтаңыз');
      return;
    }

    // Check daily limit
    final userModel = await _authService.getCurrentUserModel();
    if (userModel != null && !userModel.canUseRecipe) {
      _showPremiumDialog();
      return;
    }

    setState(() => _isGenerating = true);
    try {
      final recommendations = _recommendationService.recommendRecipes(
        ingredients: _detectedIngredients,
        language: _language,
      );
      if (recommendations.isEmpty) {
        _showError('Сәйкес рецепт табылмады');
        return;
      }

      // Save to Firestore
      final uid = _authService.currentUserId;
      if (uid != null) {
        final recipe = await _recipeService.createRecipeFromRecommendation(
          uid: uid,
          recipe: recommendations.first.recipe,
          detectedIngredients: _detectedIngredients,
          language: _language,
        );
        await _authService.incrementDailyUsage(uid);

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RecipeDetailScreen(
                recipe: recipe.copyWith(),
                recipeId: recipe.id,
              ),
            ),
          );
        }
      }
    } catch (e) {
      _showError('Рецепт жасау қатесі: $e');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showPremiumDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('⭐ Premium',
            style: TextStyle(color: AppTheme.goldAccent)),
        content: const Text(
          'Күнделікті 5 рецепт лимиті толды.\nPremium алсаңыз шексіз рецепт жасауға болады!',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Болады',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: Implement payment
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.goldAccent,
                foregroundColor: Colors.black),
            child: const Text('\$2.99/ай'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🍽️ Дастархан AI'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _language = 'kk'),
                  child: Text(
                    'ҚАЗ',
                    style: TextStyle(
                      color: _language == 'kk'
                          ? AppTheme.brightGreen
                          : AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Text(' | ',
                    style: TextStyle(color: AppTheme.textSecondary)),
                GestureDetector(
                  onTap: () => setState(() => _language = 'ru'),
                  child: Text(
                    'РУС',
                    style: TextStyle(
                      color: _language == 'ru'
                          ? AppTheme.brightGreen
                          : AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.accentGreen,
                    AppTheme.primaryGreen,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppTheme.brightGreen.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Суретке түсір,',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'рецепт дайын! 🤖',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.brightGreen,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Claude AI 20+ өнімді автоматты анықтайды',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text('🔍', style: TextStyle(fontSize: 48)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Image area
            GestureDetector(
              onTap: () => _showImageSourceDialog(),
              child: Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedImage != null
                        ? AppTheme.brightGreen
                        : AppTheme.accentGreen.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.memory(
                          _selectedImageBytes!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt,
                              size: 60,
                              color:
                                  AppTheme.brightGreen.withValues(alpha: 0.6)),
                          const SizedBox(height: 12),
                          const Text(
                            'Тоңазытқышты немесе өнімдерді\nсуретке түсіру үшін басыңыз',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),

            // Camera buttons
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.camera_alt,
                    label: '📷 Камера',
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.photo_library,
                    label: '🖼️ Галерея',
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Scanning indicator
            if (_isScanning)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: AppTheme.brightGreen,
                        strokeWidth: 2,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Claude AI өнімдерді анықтауда...',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),

            // Detected ingredients
            if (_detectedIngredients.isNotEmpty) ...[
              const Text(
                '🥕 Анықталған өнімдер:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _detectedIngredients.map((ingredient) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppTheme.brightGreen.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('✅ ', style: TextStyle(fontSize: 12)),
                        Text(
                          ingredient,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Generate recipe button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isGenerating ? null : _generateRecipe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.goldAccent,
                    foregroundColor: Colors.black,
                  ),
                  child: _isGenerating
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.black, strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text('Рецепт жасалуда...'),
                          ],
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('🍳 ', style: TextStyle(fontSize: 20)),
                            Text(
                              'Рецепт жасау',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Сурет таңдау',
              style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading:
                  const Icon(Icons.camera_alt, color: AppTheme.brightGreen),
              title: const Text('📷 Камера',
                  style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: AppTheme.brightGreen),
              title: const Text('🖼️ Галерея',
                  style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: AppTheme.accentGreen.withValues(alpha: 0.4)),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
