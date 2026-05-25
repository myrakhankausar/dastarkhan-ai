class RecipeImageCatalog {
  const RecipeImageCatalog._();

  static String? imageForRecipe({
    String? id,
    String? title,
    String? titleRu,
    String? titleEn,
  }) {
    final keys = <String>{
      if (id != null) _normalize(id),
      if (title != null) _normalize(title),
      if (titleRu != null) _normalize(titleRu),
      if (titleEn != null) _normalize(titleEn),
    };

    for (final key in keys) {
      final direct = _images[key];
      if (direct != null) return direct;
    }

    for (final entry in _images.entries) {
      if (keys.any(entry.key.contains) ||
          keys.any((key) => key.contains(entry.key))) {
        return entry.value;
      }
    }

    return null;
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-zа-яёқңғүұһәі0-9]+'), ' ')
        .trim();
  }

  static const Map<String, String> _images = {
    'recipe country potatoes':
        'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=1200&q=80',
    'country style potatoes':
        'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=1200&q=80',
    'картошка по деревенски':
        'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=1200&q=80',
    'recipe potato wedges':
        'https://images.unsplash.com/photo-1541592106381-b31e9677c0e5?auto=format&fit=crop&w=1200&q=80',
    'potato wedges':
        'https://images.unsplash.com/photo-1541592106381-b31e9677c0e5?auto=format&fit=crop&w=1200&q=80',
    'картофельные дольки':
        'https://images.unsplash.com/photo-1541592106381-b31e9677c0e5?auto=format&fit=crop&w=1200&q=80',
    'recipe mashed potatoes':
        'https://images.unsplash.com/photo-1608500218890-c4f0c1d41f9b?auto=format&fit=crop&w=1200&q=80',
    'mashed potatoes':
        'https://images.unsplash.com/photo-1608500218890-c4f0c1d41f9b?auto=format&fit=crop&w=1200&q=80',
    'картофельное пюре':
        'https://images.unsplash.com/photo-1608500218890-c4f0c1d41f9b?auto=format&fit=crop&w=1200&q=80',
    'recipe french fries':
        'https://images.unsplash.com/photo-1576107232684-1279f390859f?auto=format&fit=crop&w=1200&q=80',
    'french fries':
        'https://images.unsplash.com/photo-1576107232684-1279f390859f?auto=format&fit=crop&w=1200&q=80',
    'картофель фри':
        'https://images.unsplash.com/photo-1576107232684-1279f390859f?auto=format&fit=crop&w=1200&q=80',
    'recipe baked potatoes':
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?auto=format&fit=crop&w=1200&q=80',
    'baked potatoes':
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?auto=format&fit=crop&w=1200&q=80',
    'запеченный картофель':
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?auto=format&fit=crop&w=1200&q=80',
    'recipe potato casserole':
        'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?auto=format&fit=crop&w=1200&q=80',
    'potato casserole':
        'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?auto=format&fit=crop&w=1200&q=80',
    'картофельная запеканка':
        'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?auto=format&fit=crop&w=1200&q=80',
    'recipe roasted potatoes':
        'https://images.unsplash.com/photo-1519676867240-f03562e64548?auto=format&fit=crop&w=1200&q=80',
    'roasted potatoes':
        'https://images.unsplash.com/photo-1519676867240-f03562e64548?auto=format&fit=crop&w=1200&q=80',
    'запеченный картофель с травами':
        'https://images.unsplash.com/photo-1519676867240-f03562e64548?auto=format&fit=crop&w=1200&q=80',
    'recipe plov':
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=1200&q=80',
    'preset plov':
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=1200&q=80',
    'plov':
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=1200&q=80',
    'плов':
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=1200&q=80',
    'палау':
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=1200&q=80',
    'meat pilaf':
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=1200&q=80',
    'recipe beef rice bowl':
        'assets/images/recipes/rice_meat.jpg',
    'beef rice bowl':
        'assets/images/recipes/rice_meat.jpg',
    'rice bowl':
        'assets/images/recipes/rice_meat.jpg',
    'rice with meat':
        'assets/images/recipes/rice_meat.jpg',
    'рис с мясом':
        'assets/images/recipes/rice_meat.jpg',
    'recipe fried rice meat':
        'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=1200&q=80',
    'fried rice with meat':
        'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=1200&q=80',
    'жареный рис с мясом':
        'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=1200&q=80',
    'recipe meat rice casserole':
        'assets/images/recipes/meat_carrot_rice.jpg',
    'meat rice casserole':
        'assets/images/recipes/meat_carrot_rice.jpg',
    'meat with carrot and rice':
        'assets/images/recipes/meat_carrot_rice.jpg',
    'мясо с морковью и рисом':
        'assets/images/recipes/meat_carrot_rice.jpg',
    'рисовая запеканка с мясом':
        'assets/images/recipes/meat_carrot_rice.jpg',
    'borscht': 'assets/images/recipes/borscht.png',
    'борщ': 'assets/images/recipes/borscht.png',
    'burger': 'assets/images/recipes/burger.png',
    'бургер': 'assets/images/recipes/burger.png',
    'fruit salad':
        'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=1200&q=80',
    'фруктовый салат':
        'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=1200&q=80',
    'жеміс салаты':
        'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=1200&q=80',
    'smoothie':
        'https://images.unsplash.com/photo-1502741338009-cac2772e18bc?auto=format&fit=crop&w=1200&q=80',
    'recipe orange smoothie':
        'https://images.unsplash.com/photo-1502741338009-cac2772e18bc?auto=format&fit=crop&w=1200&q=80',
    'orange smoothie':
        'https://images.unsplash.com/photo-1502741338009-cac2772e18bc?auto=format&fit=crop&w=1200&q=80',
    'апельсиновый смузи':
        'https://images.unsplash.com/photo-1502741338009-cac2772e18bc?auto=format&fit=crop&w=1200&q=80',
    'recipe orange juice':
        'https://images.unsplash.com/photo-1600271886742-f049cd5bba3f?auto=format&fit=crop&w=1200&q=80',
    'fresh orange juice':
        'https://images.unsplash.com/photo-1600271886742-f049cd5bba3f?auto=format&fit=crop&w=1200&q=80',
    'свежий апельсиновый сок':
        'https://images.unsplash.com/photo-1600271886742-f049cd5bba3f?auto=format&fit=crop&w=1200&q=80',
    'recipe orange dessert':
        'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=1200&q=80',
    'orange dessert':
        'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=1200&q=80',
    'апельсиновый десерт':
        'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=1200&q=80',
    'omelette': 'assets/images/recipes/omelette.png',
    'омлет': 'assets/images/recipes/omelette.png',
    'паста': 'assets/images/recipes/pasta.png',
    'pasta': 'assets/images/recipes/pasta.png',
    'vegetable salad': 'assets/images/recipes/vegetable_salad.png',
    'овощной салат': 'assets/images/recipes/vegetable_salad.png',
    'салат': 'assets/images/recipes/vegetable_salad.png',
    'sandwich': 'assets/images/recipes/food_placeholder.png',
    'pancakes': 'assets/images/recipes/food_placeholder.png',
    'манты': 'assets/images/recipes/food_placeholder.png',
    'manty': 'assets/images/recipes/food_placeholder.png',
    'бешбармак': 'assets/images/recipes/beshbarmak.png',
    'beshbarmak': 'assets/images/recipes/beshbarmak.png',
    'lagman': 'assets/images/recipes/lagman.png',
    'лагман': 'assets/images/recipes/lagman.png',
    'chicken soup': 'assets/images/recipes/chicken_soup.png',
    'soup': 'assets/images/recipes/chicken_soup.png',
    'fried rice': 'assets/images/recipes/beef_rice_bowl.png',
    'жареный рис': 'assets/images/recipes/beef_rice_bowl.png',
  };
}
