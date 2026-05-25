import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/recipe_provider.dart';
import '../../utils/app_localizations.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/recipe_card.dart';
import '../recipe_detail_screen.dart';

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<RecipeProvider>().favoriteRecipes;

    return Scaffold(
      appBar: AppBar(title: Text(context.t('favorites'))),
      body: SafeArea(
        child: items.isEmpty
            ? EmptyState(
                icon: '💚',
                title: context.t('favorites_empty_title'),
                description: context.t('favorites_empty_subtitle'),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                children: items
                    .map(
                      (recipe) => RecipeCard(
                        recipe: recipe,
                        onFavoriteToggle: () => context
                            .read<RecipeProvider>()
                            .toggleFavorite(recipe.id),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailScreen(
                              recipe: recipe,
                              recipeId: recipe.id,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }
}
