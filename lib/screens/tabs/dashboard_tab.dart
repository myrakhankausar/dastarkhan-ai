import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/session_controller.dart';
import '../../providers/recipe_provider.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/recipe_card.dart';
import '../premium_screen.dart';
import '../recipe_detail_screen.dart';
import '../scan/camera_scan_screen.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final recipes = context.watch<RecipeProvider>().featuredRecipes;
    final user = session.user;
    final limitReached = user != null && !user.isPremium && !user.canUseRecipe;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dastarkhan AI'),
        actions: [
          if (user?.isPremium != true)
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PremiumScreen()),
              ),
              icon: const Icon(Icons.workspace_premium_rounded, size: 18),
              label: const Text('Premium'),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.paddingOf(context).bottom + 120,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.heroGradient,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user == null
                        ? 'Cook smarter with AI'
                        : context.t('hello_user', params: {'name': user.name}),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Discover polished recipes, scan ingredients with AI, and unlock premium whenever you need unlimited access.',
                    style: TextStyle(
                      color: Color(0xFFF2F6F1),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CameraScanScreen(),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.goldAccent,
                            foregroundColor: Colors.black,
                          ),
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: const Text('Scan Ingredients'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GlassCard(
              child: Row(
                children: [
                  Expanded(
                    child: _QuickStat(
                      title: 'Recipes viewed today',
                      value: user == null
                          ? '0 / 5'
                          : '${user.dailyRecipesUsed} / ${user.dailyLimit}',
                    ),
                  ),
                  Expanded(
                    child: _QuickStat(
                      title: 'Plan',
                      value: user?.isPremium == true ? 'Premium' : 'Free',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: context.t('suggested_recipes'),
              subtitle: 'Real images, real recipe data, and polished cards.',
            ),
            const SizedBox(height: 12),
            for (final recipe in recipes)
              RecipeCard(
                recipe: recipe,
                locked: limitReached,
                onFavoriteToggle: () =>
                    context.read<RecipeProvider>().toggleFavorite(recipe.id),
                onTap: () => _openRecipe(context, recipe, limitReached),
              ),
          ],
        ),
      ),
    );
  }

  void _openRecipe(BuildContext context, recipe, bool limitReached) {
    if (limitReached) {
      showPremiumLimitDialog(context);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(
          recipe: recipe,
          recipeId: recipe.id,
        ),
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(color: AppTheme.themedTextSecondary(context)),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: AppTheme.themedTextPrimary(context),
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}
