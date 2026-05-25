import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/session_controller.dart';
import '../models/recipe_model.dart';
import '../providers/recipe_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/recipe_thumbnail.dart';
import 'premium_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.recipeId,
  });

  final RecipeModel recipe;
  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  bool _checked = false;
  bool _hasAccess = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAccess());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final recipe = provider.recipeById(widget.recipeId) ?? widget.recipe;
    final language = Localizations.localeOf(context).languageCode;

    if (!_checked) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_hasAccess) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 330,
              backgroundColor: AppTheme.primaryGreen,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
              actions: [
                IconButton(
                  onPressed: () =>
                      context.read<RecipeProvider>().toggleFavorite(recipe.id),
                  icon: Icon(
                    recipe.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: recipe.isFavorite
                        ? Colors.redAccent
                        : AppTheme.goldAccent,
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    RecipeThumbnail(
                      imageUrl: recipe.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: 0,
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x22000000),
                            Color(0x33000000),
                            Color(0xCC000000),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 28,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recipe.localizedTitle(language),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            recipe.localizedDescription(language),
                            style: const TextStyle(
                              color: Color(0xFFF7F7F7),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _HeroPill(
                                  recipe.localizedCookingTimeDisplay(language)),
                              _HeroPill(
                                  recipe.localizedServingsDisplay(language)),
                              _HeroPill(
                                  '⭐ ${recipe.rating.toStringAsFixed(1)}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    GlassCard(
                      child: _Section(
                        title: 'Ingredients',
                        children: recipe
                            .localizedIngredients(language)
                            .map(
                              (ingredient) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppTheme.softGreen,
                                ),
                                title: Text(ingredient),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlassCard(
                      child: _Section(
                        title: 'Cooking Steps',
                        children: recipe
                            .localizedSteps(language)
                            .asMap()
                            .entries
                            .map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: AppTheme.goldAccent
                                          .withValues(alpha: 0.18),
                                      child: Text(
                                        '${entry.key + 1}',
                                        style: const TextStyle(
                                          color: AppTheme.goldAccent,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        entry.value,
                                        style: TextStyle(
                                          color: AppTheme.themedTextPrimary(
                                              context),
                                          height: 1.55,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlassCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: _InfoStat(
                              label: 'Cuisine',
                              value: recipe.localizedCuisine(language),
                            ),
                          ),
                          Expanded(
                            child: _InfoStat(
                              label: 'Difficulty',
                              value: recipe.difficultyEn,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkAccess() async {
    final session = context.read<SessionController>();
    if (session.user == null || session.user!.isPremium) {
      if (!mounted) return;
      setState(() {
        _checked = true;
        _hasAccess = true;
      });
      return;
    }

    final allowed = await session.consumeRecipeDetailOpen();
    if (!mounted) return;

    if (!allowed) {
      setState(() {
        _checked = true;
        _hasAccess = false;
      });
      await showPremiumLimitDialog(context);
      if (mounted) Navigator.pop(context);
      return;
    }

    setState(() {
      _checked = true;
      _hasAccess = true;
    });
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppTheme.themedTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _InfoStat extends StatelessWidget {
  const _InfoStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: AppTheme.themedTextSecondary(context)),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: AppTheme.themedTextPrimary(context),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
