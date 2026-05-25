import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/scan_controller.dart';
import '../../providers/recipe_provider.dart';
import '../../repositories/dastarkhan_repository.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/recipe_card.dart';
import '../premium_screen.dart';
import '../recipe_detail_screen.dart';

class IngredientResultScreen extends StatelessWidget {
  const IngredientResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scan = context.watch<ScanController>();
    final repository = context.read<DastarkhanRepository>();
    final language = Localizations.localeOf(context).languageCode;
    final recommendations = repository.getIngredientRecommendations(
      ingredients: scan.detectedIngredients,
      language: language,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('AI Recommendations')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detected ingredients',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (scan.detectedIngredients.isEmpty)
                    Text(
                      scan.error ??
                          scan.notice ??
                          'Couldn\'t recognize food. Try brighter photo.',
                      style: const TextStyle(
                        color: AppTheme.errorRed,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else ...[
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: scan.detectedIngredients
                          .map(
                            (ingredient) => Chip(
                              label: Text(ingredient),
                              backgroundColor:
                                  AppTheme.softGreen.withValues(alpha: 0.12),
                              side: BorderSide.none,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  if (scan.notice != null && scan.notice!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      scan.notice!,
                      style: TextStyle(
                          color: AppTheme.themedTextSecondary(context)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (scan.detectedIngredients.isEmpty)
              const GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Try again with:',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 10),
                    Text('Couldn\'t recognize food. Try brighter photo.'),
                    SizedBox(height: 6),
                    Text('Move camera closer.'),
                    SizedBox(height: 6),
                    Text('Try placing ingredients separately.'),
                  ],
                ),
              )
            else ...[
              for (final recommendation in recommendations)
                RecipeCard(
                  recipe: recommendation.recipe,
                  matchedIngredients: recommendation.matchedIngredients,
                  missingIngredients: recommendation.missingIngredients,
                  onFavoriteToggle: () => context
                      .read<RecipeProvider>()
                      .toggleFavorite(recommendation.recipe.id),
                  onTap: () => _openRecommendation(context, recommendation),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openRecommendation(BuildContext context, recommendation) async {
    final selectedRecipe = await context
        .read<ScanController>()
        .generateRecipe(recommendation: recommendation);

    if (!context.mounted) return;

    if (context.read<ScanController>().needsPremium) {
      await showPremiumLimitDialog(context);
      return;
    }

    if (selectedRecipe == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<ScanController>().error ?? 'No matching recipe found.',
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(
          recipe: selectedRecipe,
          recipeId: selectedRecipe.id,
        ),
      ),
    );
  }
}
