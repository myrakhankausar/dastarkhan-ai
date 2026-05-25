import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/session_controller.dart';
import '../../models/recipe_model.dart';
import '../../providers/recipe_provider.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/recipe_card.dart';
import '../premium_screen.dart';
import '../recipe_detail_screen.dart';

class ShoppingTab extends StatefulWidget {
  const ShoppingTab({super.key});

  @override
  State<ShoppingTab> createState() => _ShoppingTabState();
}

class _ShoppingTabState extends State<ShoppingTab> {
  String _selectedCategory = 'all';

  static const _categories = [
    'all',
    'traditional',
    'soups',
    'salads',
    'fast_food',
    'european',
  ];

  static const _stores = [
    _StoreItem(
      storeName: 'Magnum',
      freshnessLabel: 'Fresh',
      priceLabel: '690 ₸/kg',
      url: 'https://magnum.kz/',
    ),
    _StoreItem(
      storeName: 'Small',
      freshnessLabel: 'New arrival',
      priceLabel: '540 ₸',
      url: 'https://small.kz/',
    ),
    _StoreItem(
      storeName: 'Galmart',
      freshnessLabel: 'Sale',
      priceLabel: '890 ₸',
      url: 'https://galmart.kz/',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final provider = context.watch<RecipeProvider>();
    final user = session.user;
    final limitReached = user != null && !user.isPremium && !user.canUseRecipe;
    final recipes = _filteredRecipes(provider.allRecipes);

    return Scaffold(
      appBar: AppBar(title: Text(context.t('recommendations'))),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.paddingOf(context).bottom + 140,
          ),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.t('smart_recommendations'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.themedTextPrimary(context),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.t('shopping_subtitle'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.themedTextSecondary(context),
                        ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _categories.map((category) {
                        final selected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: ChoiceChip(
                            label: Text(_categoryLabel(context, category)),
                            selected: selected,
                            onSelected: (_) {
                              setState(() => _selectedCategory = category);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ...recipes.map(
              (recipe) => RecipeCard(
                recipe: recipe,
                locked: limitReached,
                matchedIngredients: recipe
                    .localizedIngredients(
                      Localizations.localeOf(context).languageCode,
                    )
                    .take(4)
                    .toList(),
                onFavoriteToggle: () =>
                    context.read<RecipeProvider>().toggleFavorite(recipe.id),
                onTap: () {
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
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.t('stores_title'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.themedTextPrimary(context),
                  ),
            ),
            const SizedBox(height: 12),
            ..._stores.map(
              (store) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppTheme.softGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.local_grocery_store_rounded,
                          color: AppTheme.softGreen,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.storeName,
                              style: TextStyle(
                                color: AppTheme.themedTextPrimary(context),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${store.freshnessLabel} • ${store.priceLabel}',
                              style: TextStyle(
                                color: AppTheme.themedTextSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openStore(store.url),
                        child: Text(context.t('go_to_store')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<RecipeModel> _filteredRecipes(List<RecipeModel> recipes) {
    if (_selectedCategory == 'all') return recipes;
    return recipes
        .where((recipe) => recipe.category == _selectedCategory)
        .toList(growable: false);
  }

  String _categoryLabel(BuildContext context, String category) {
    switch (category) {
      case 'traditional':
        return context.t('traditional');
      case 'soups':
        return context.t('soups');
      case 'salads':
        return context.t('salads');
      case 'fast_food':
        return context.t('fast_food');
      case 'european':
        return context.t('european');
      default:
        return context.t('all');
    }
  }

  Future<void> _openStore(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _StoreItem {
  const _StoreItem({
    required this.storeName,
    required this.freshnessLabel,
    required this.priceLabel,
    required this.url,
  });

  final String storeName;
  final String freshnessLabel;
  final String priceLabel;
  final String url;
}
