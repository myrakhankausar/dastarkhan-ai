import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/recipe_model.dart';
import '../utils/app_theme.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.onFavoriteToggle,
    this.locked = false,
    this.matchedIngredients = const [],
    this.missingIngredients = const [],
  });

  final RecipeModel recipe;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteToggle;
  final bool locked;
  final List<String> matchedIngredients;
  final List<String> missingIngredients;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Ink(
            decoration: BoxDecoration(
              color: AppTheme.themedSurfacePanel(context),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          _RecipeHeroImage(imageUrl: recipe.imageUrl),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: IconButton.filledTonal(
                              onPressed: onFavoriteToggle,
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.9),
                                foregroundColor: recipe.isFavorite
                                    ? Colors.redAccent
                                    : AppTheme.goldAccent,
                              ),
                              icon: Icon(
                                recipe.isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        recipe.localizedTitle(languageCode),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.themedTextPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        recipe.localizedDescription(languageCode),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.themedTextSecondary(context),
                          height: 1.35,
                        ),
                      ),
                      if (matchedIngredients.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: matchedIngredients
                              .map(
                                (item) => Chip(
                                  label: Text(item),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: AppTheme.softGreen
                                      .withValues(alpha: 0.12),
                                  side: BorderSide.none,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (missingIngredients.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Missing ingredients',
                          style: TextStyle(
                            color: AppTheme.themedTextPrimary(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: missingIngredients
                              .map(
                                (item) => Chip(
                                  label: Text(item),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: const Color(0xFFF6E7C8),
                                  side: BorderSide.none,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _MetaPill(
                            icon: Icons.schedule_rounded,
                            label: recipe
                                .localizedCookingTimeDisplay(languageCode),
                          ),
                          const SizedBox(width: 8),
                          _MetaPill(
                            icon: Icons.people_alt_rounded,
                            label:
                                recipe.localizedServingsDisplay(languageCode),
                          ),
                          const SizedBox(width: 8),
                          _MetaPill(
                            icon: Icons.star_rounded,
                            label: recipe.rating.toStringAsFixed(1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (locked)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          color: Colors.black.withValues(alpha: 0.28),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_rounded,
                                  color: Colors.white, size: 28),
                              SizedBox(height: 8),
                              Text(
                                'Premium required',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecipeHeroImage extends StatelessWidget {
  const _RecipeHeroImage({
    required this.imageUrl,
  });

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final source = imageUrl ?? '';
    final isNetwork =
        source.startsWith('http://') || source.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: isNetwork
          ? Image.network(
              source,
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _ImageFallback(),
            )
          : source.isNotEmpty
              ? Image.asset(
                  source,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const _ImageFallback(),
                )
              : const _ImageFallback(),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      width: double.infinity,
      color: AppTheme.softGreen.withValues(alpha: 0.08),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported,
        color: AppTheme.themedTextSecondary(context),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.softGreen.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppTheme.goldAccent),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.themedTextPrimary(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
