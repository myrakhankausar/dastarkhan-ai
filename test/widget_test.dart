import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dastarkhan_ai/models/recipe_model.dart';
import 'package:dastarkhan_ai/utils/app_theme.dart';
import 'package:dastarkhan_ai/widgets/recipe_card.dart';

void main() {
  testWidgets('RecipeCard renders recipe details', (WidgetTester tester) async {
    final recipe = RecipeModel(
      id: 'recipe-1',
      title: 'Бешбармақ',
      titleRu: 'Бешбармак',
      ingredients: ['Ет', 'Қамыр'],
      steps: ['Қайнатыңыз', 'Ұсыныңыз'],
      cookingTimeMinutes: 45,
      servings: 4,
      rating: 4,
      isFavorite: true,
      createdAt: DateTime(2026, 1, 1),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('kk'),
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: RecipeCard(
            recipe: recipe,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Бешбар'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('4 servings'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });
}
