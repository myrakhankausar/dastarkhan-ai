import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/recipe_service.dart';
import '../../models/recipe_model.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../recipe_detail_screen.dart';
import '../../widgets/recipe_card.dart';

class RecipesTab extends StatelessWidget {
  const RecipesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService().currentUserId;
    final recipeService = RecipeService();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('recipes_title')),
      ),
      body: uid == null
          ? Center(
              child: Text(
                context.t('login_required'),
                style: TextStyle(color: AppTheme.themedTextSecondary(context)),
              ),
            )
          : StreamBuilder<List<RecipeModel>>(
              stream: recipeService.getUserRecipes(uid),
              builder: (ctx, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: AppTheme.brightGreen),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🍽️', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 16),
                        Text(
                          context.t('recipes_empty'),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.themedTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.t('recipes_empty_subtitle'),
                          style: TextStyle(
                            color: AppTheme.themedTextSecondary(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (ctx, i) {
                    final recipe = snapshot.data![i];
                    return RecipeCard(
                      recipe: recipe,
                      onTap: () {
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
                    );
                  },
                );
              },
            ),
    );
  }
}
