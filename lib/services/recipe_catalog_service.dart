import '../models/recipe_model.dart';

class RecipeCatalogService {
  const RecipeCatalogService();

  List<RecipeModel> getRecipes() =>
      _recipes.map((recipe) => recipe.copyWith()).toList();

  List<RecipeModel> getFeaturedRecipes() =>
      getRecipes().take(5).toList(growable: false);

  List<RecipeModel> recommendRecipes({
    required List<String> detectedIngredients,
    int limit = 6,
  }) {
    final normalizedInputs = detectedIngredients
        .map(_normalizeIngredient)
        .whereType<String>()
        .toSet();

    if (normalizedInputs.isEmpty) {
      return getFeaturedRecipes();
    }

    final scored = _recipes
        .map((recipe) {
          final recipeKeys = recipe.recognizedIngredientsEn
              .map((item) => _normalizeIngredient(item))
              .whereType<String>()
              .toSet();
          final matched = recipeKeys.intersection(normalizedInputs);
          final score = (matched.length / recipeKeys.length) +
              (matched.length * 0.15) +
              (recipe.rating * 0.01);
          return (recipe: recipe, score: score);
        })
        .where((entry) => entry.score > 0.18)
        .toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored
        .take(limit)
        .map((entry) => entry.recipe.copyWith())
        .toList(growable: false);
  }

  List<String> ingredientChipsFor(
    RecipeModel recipe,
    List<String> detectedIngredients,
    String language,
  ) {
    final normalizedInputs = detectedIngredients
        .map(_normalizeIngredient)
        .whereType<String>()
        .toSet();

    return recipe
        .localizedIngredients(language)
        .where((ingredient) {
          final normalized = _normalizeIngredient(ingredient);
          return normalized != null && normalizedInputs.contains(normalized);
        })
        .take(4)
        .toList(growable: false);
  }

  String? _normalizeIngredient(String value) {
    final cleaned = value.toLowerCase().trim();
    if (cleaned.isEmpty) return null;

    for (final entry in _aliases.entries) {
      if (entry.value.any(cleaned.contains)) {
        return entry.key;
      }
    }
    return null;
  }
}

const Map<String, List<String>> _aliases = {
  'rice': ['rice', 'рис', 'күріш'],
  'beef': ['beef', 'говядина', 'сиыр'],
  'lamb': ['lamb', 'баранина', 'қой еті'],
  'carrot': ['carrot', 'морковь', 'сәбіз'],
  'onion': ['onion', 'лук', 'пияз'],
  'garlic': ['garlic', 'чеснок', 'сарымсақ'],
  'beetroot': ['beet', 'beetroot', 'свекла', 'қызылша'],
  'cabbage': ['cabbage', 'капуста', 'қырыққабат'],
  'potato': ['potato', 'картофель', 'картоп'],
  'bread': ['bread', 'хлеб', 'нан'],
  'cheese': ['cheese', 'сыр', 'ірімшік'],
  'tomato': ['tomato', 'помидор', 'қызанақ'],
  'cucumber': ['cucumber', 'огурец', 'қияр'],
  'lettuce': ['lettuce', 'салат', 'жапырақ салат'],
  'bell pepper': ['pepper', 'перец', 'бұрыш'],
  'egg': ['egg', 'яйцо', 'жұмыртқа'],
  'chicken': ['chicken', 'курица', 'тауық'],
};

final List<RecipeModel> _recipes = [
  RecipeModel(
    id: 'recipe-plov',
    title: 'Палау',
    titleRu: 'Плов',
    titleEn: 'Plov',
    description:
        'Хош иісті күріш, сәбіз және етпен дайындалатын тойымды шығыс асы.',
    descriptionRu:
        'Ароматный рис с мясом, морковью и чесноком в классическом казане.',
    descriptionEn:
        'A fragrant rice pilaf with tender meat, carrot, and garlic.',
    ingredients: const [
      'Күріш',
      'Сиыр еті немесе қой еті',
      'Сәбіз',
      'Пияз',
      'Сарымсақ',
      'Өсімдік майы',
      'Зире',
      'Тұз',
    ],
    ingredientsRu: const [
      'Рис',
      'Говядина или баранина',
      'Морковь',
      'Лук',
      'Чеснок',
      'Растительное масло',
      'Зира',
      'Соль',
    ],
    ingredientsEn: const [
      'Rice',
      'Beef or lamb',
      'Carrot',
      'Onion',
      'Garlic',
      'Vegetable oil',
      'Cumin',
      'Salt',
    ],
    recognizedIngredients: const ['Күріш', 'Ет', 'Сәбіз', 'Пияз', 'Сарымсақ'],
    recognizedIngredientsRu: const ['Рис', 'Мясо', 'Морковь', 'Лук', 'Чеснок'],
    recognizedIngredientsEn: const [
      'Rice',
      'Beef',
      'Carrot',
      'Onion',
      'Garlic'
    ],
    steps: const [
      'Күрішті жуып, 20 минут жылы суға жібітіңіз.',
      'Қазанда майды қыздырып, етті қызарғанша қуырыңыз.',
      'Пияз бен сәбізді қосып, жұмсарғанша қуырыңыз.',
      'Тұз, зире және бүтін сарымсақты қосыңыз.',
      'Күрішті үстіне жайып, ыстық су құйып, баяу отта пісіріңіз.',
      'Суы сіңген соң демалдырып, араластырмай ұсыныңыз.',
    ],
    stepsRu: const [
      'Промойте рис и замочите его в теплой воде на 20 минут.',
      'Разогрейте масло в казане и обжарьте мясо до румяной корочки.',
      'Добавьте лук и морковь, готовьте до мягкости.',
      'Приправьте солью, зирой и положите головку чеснока.',
      'Распределите рис сверху, влейте горячую воду и варите на слабом огне.',
      'Когда вода впитается, дайте плову настояться и подавайте.',
    ],
    stepsEn: const [
      'Rinse the rice and soak it in warm water for 20 minutes.',
      'Heat the oil in a heavy pot and brown the meat.',
      'Add onion and carrot and cook until softened.',
      'Season with salt, cumin, and a whole head of garlic.',
      'Spread the rice on top, pour in hot water, and simmer gently.',
      'Let the plov rest once the liquid is absorbed, then serve.',
    ],
    cookingTimeMinutes: 65,
    servings: 6,
    rating: 4.9,
    imageUrl:
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=1200&q=80',
    language: 'kk',
    category: 'traditional',
    cuisine: 'Қазақ асханасы',
    cuisineRu: 'Казахская кухня',
    cuisineEn: 'Kazakh cuisine',
    difficulty: 'Орташа',
    difficultyRu: 'Средне',
    difficultyEn: 'Medium',
    createdAt: DateTime(2026, 5, 24),
  ),
  RecipeModel(
    id: 'recipe-borscht',
    title: 'Борщ',
    titleRu: 'Борщ',
    titleEn: 'Borscht',
    description: 'Қызылша, қырыққабат және сиыр етімен қайнатылатын қою сорпа.',
    descriptionRu: 'Густой суп со свеклой, капустой, картофелем и говядиной.',
    descriptionEn: 'A rich beet soup with cabbage, potato, and beef.',
    ingredients: const [
      'Қызылша',
      'Қырыққабат',
      'Картоп',
      'Сәбіз',
      'Пияз',
      'Сиыр еті',
      'Томат пастасы',
      'Сарымсақ',
    ],
    ingredientsRu: const [
      'Свекла',
      'Капуста',
      'Картофель',
      'Морковь',
      'Лук',
      'Говядина',
      'Томатная паста',
      'Чеснок',
    ],
    ingredientsEn: const [
      'Beetroot',
      'Cabbage',
      'Potato',
      'Carrot',
      'Onion',
      'Beef',
      'Tomato paste',
      'Garlic',
    ],
    recognizedIngredients: const [
      'Қызылша',
      'Қырыққабат',
      'Картоп',
      'Сиыр еті'
    ],
    recognizedIngredientsRu: const [
      'Свекла',
      'Капуста',
      'Картофель',
      'Говядина'
    ],
    recognizedIngredientsEn: const ['Beetroot', 'Cabbage', 'Potato', 'Beef'],
    steps: const [
      'Сиыр етінен сорпа қайнатып, етті бөлек алыңыз.',
      'Қызылша, сәбіз және пиязды табада томат пастасымен қуырыңыз.',
      'Сорпаға картоп пен қырыққабатты салыңыз.',
      'Қуырылған көкөністерді қосып, баяу отта пісіріңіз.',
      'Етті қайта салып, сарымсақ қосып 10 минут тұндырыңыз.',
      'Қаймақ пен көкпен ұсыныңыз.',
    ],
    stepsRu: const [
      'Сварите бульон из говядины и выньте мясо отдельно.',
      'Обжарьте свеклу, морковь и лук с томатной пастой.',
      'Добавьте в бульон картофель и капусту.',
      'Переложите зажарку в кастрюлю и варите на слабом огне.',
      'Верните мясо, добавьте чеснок и дайте супу настояться 10 минут.',
      'Подавайте со сметаной и зеленью.',
    ],
    stepsEn: const [
      'Simmer beef to make a broth and set the cooked meat aside.',
      'Saute beetroot, carrot, and onion with tomato paste.',
      'Add potato and cabbage to the broth.',
      'Stir in the sauteed vegetables and cook gently.',
      'Return the beef, add garlic, and let the soup rest for 10 minutes.',
      'Serve with sour cream and fresh herbs.',
    ],
    cookingTimeMinutes: 90,
    servings: 6,
    rating: 4.8,
    imageUrl:
        'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=1200&q=80',
    language: 'kk',
    category: 'soups',
    cuisine: 'Шығыс Еуропа асханасы',
    cuisineRu: 'Восточноевропейская кухня',
    cuisineEn: 'Eastern European cuisine',
    difficulty: 'Орташа',
    difficultyRu: 'Средне',
    difficultyEn: 'Medium',
    createdAt: DateTime(2026, 5, 24),
  ),
  RecipeModel(
    id: 'recipe-beef-rice-bowl',
    title: 'Сиыр еті қосылған күріш боулы',
    titleRu: 'Рис боул с говядиной',
    titleEn: 'Rice Bowl with Beef',
    description:
        'Жұмсақ сиыр еті, буға піскен күріш және балғын көкөністерден жасалған тез түскі ас.',
    descriptionRu: 'Быстрый боул с говядиной, рисом и свежими овощами.',
    descriptionEn:
        'A quick lunch bowl with beef, steamed rice, and fresh vegetables.',
    ingredients: const [
      'Күріш',
      'Сиыр еті',
      'Қияр',
      'Сәбіз',
      'Соя тұздығы',
      'Күнжіт',
      'Жасыл пияз',
    ],
    ingredientsRu: const [
      'Рис',
      'Говядина',
      'Огурец',
      'Морковь',
      'Соевый соус',
      'Кунжут',
      'Зеленый лук',
    ],
    ingredientsEn: const [
      'Rice',
      'Beef',
      'Cucumber',
      'Carrot',
      'Soy sauce',
      'Sesame',
      'Green onion',
    ],
    recognizedIngredients: const ['Күріш', 'Сиыр еті', 'Сәбіз', 'Қияр'],
    recognizedIngredientsRu: const ['Рис', 'Говядина', 'Морковь', 'Огурец'],
    recognizedIngredientsEn: const ['Rice', 'Beef', 'Carrot', 'Cucumber'],
    steps: const [
      'Күрішті бөлек пісіріп алыңыз.',
      'Сиыр етін жіңішке жолақтап турап, соя тұздығымен қуырыңыз.',
      'Сәбіз бен қиярды жіңішке етіп тураңыз.',
      'Боулға күрішті, үстіне ет пен көкөністерді салыңыз.',
      'Күнжіт және жасыл пиязбен безендіріп ұсыныңыз.',
    ],
    stepsRu: const [
      'Отдельно отварите рис.',
      'Нарежьте говядину тонкими полосками и быстро обжарьте с соевым соусом.',
      'Тонко нарежьте морковь и огурец.',
      'Выложите в боул рис, сверху мясо и овощи.',
      'Посыпьте кунжутом и зеленым луком перед подачей.',
    ],
    stepsEn: const [
      'Cook the rice separately.',
      'Slice the beef thinly and stir-fry it with soy sauce.',
      'Julienne the carrot and cucumber.',
      'Add the rice to a bowl and top with the beef and vegetables.',
      'Finish with sesame seeds and green onion.',
    ],
    cookingTimeMinutes: 30,
    servings: 2,
    rating: 4.7,
    imageUrl:
        'https://images.unsplash.com/photo-1515003197210-e0cd71810b5f?auto=format&fit=crop&w=1200&q=80',
    language: 'kk',
    category: 'european',
    cuisine: 'Фьюжн',
    cuisineRu: 'Фьюжн',
    cuisineEn: 'Fusion',
    difficulty: 'Жеңіл',
    difficultyRu: 'Легко',
    difficultyEn: 'Easy',
    createdAt: DateTime(2026, 5, 24),
  ),
  RecipeModel(
    id: 'recipe-sandwich',
    title: 'Клаб-сэндвич',
    titleRu: 'Клаб-сэндвич',
    titleEn: 'Club Sandwich',
    description:
        'Қуырылған нан, тауық еті, қызанақ және ірімшік қосылған жеңіл тіскебасар.',
    descriptionRu:
        'Сытный сэндвич с курицей, сыром, томатом и хрустящим хлебом.',
    descriptionEn:
        'A hearty sandwich with chicken, cheese, tomato, and toasted bread.',
    ingredients: const [
      'Нан',
      'Тауық еті',
      'Ірімшік',
      'Қызанақ',
      'Салат жапырағы',
      'Майонез',
    ],
    ingredientsRu: const [
      'Хлеб',
      'Курица',
      'Сыр',
      'Помидор',
      'Листья салата',
      'Майонез',
    ],
    ingredientsEn: const [
      'Bread',
      'Chicken',
      'Cheese',
      'Tomato',
      'Lettuce',
      'Mayonnaise',
    ],
    recognizedIngredients: const ['Нан', 'Тауық еті', 'Ірімшік', 'Қызанақ'],
    recognizedIngredientsRu: const ['Хлеб', 'Курица', 'Сыр', 'Помидор'],
    recognizedIngredientsEn: const ['Bread', 'Chicken', 'Cheese', 'Tomato'],
    steps: const [
      'Нанды табада немесе тостерде қытырлақ етіп қуырыңыз.',
      'Тауық етін пісіріп, жұқалап тураңыз.',
      'Нанға майонез жағып, салат жапырағын, тауықты, қызанақты және ірімшікті қабаттап салыңыз.',
      'Сэндвичті екіге бөліп, жылы күйде ұсыныңыз.',
    ],
    stepsRu: const [
      'Подрумяньте хлеб на сковороде или в тостере.',
      'Приготовьте курицу и тонко нарежьте ее.',
      'Смажьте хлеб майонезом и слоями выложите салат, курицу, томат и сыр.',
      'Разрежьте сэндвич пополам и подавайте теплым.',
    ],
    stepsEn: const [
      'Toast the bread in a pan or toaster until crisp.',
      'Cook the chicken and slice it thinly.',
      'Spread mayonnaise on the bread and layer lettuce, chicken, tomato, and cheese.',
      'Cut the sandwich in half and serve warm.',
    ],
    cookingTimeMinutes: 15,
    servings: 1,
    rating: 4.5,
    imageUrl:
        'https://images.unsplash.com/photo-1553909489-cd47e0907980?auto=format&fit=crop&w=1200&q=80',
    language: 'kk',
    category: 'fast_food',
    cuisine: 'Еуропалық',
    cuisineRu: 'Европейская',
    cuisineEn: 'European',
    difficulty: 'Жеңіл',
    difficultyRu: 'Легко',
    difficultyEn: 'Easy',
    createdAt: DateTime(2026, 5, 24),
  ),
  RecipeModel(
    id: 'recipe-vegetable-rice',
    title: 'Көкөністі күріш',
    titleRu: 'Рис с овощами',
    titleEn: 'Rice with Vegetables',
    description:
        'Түсті бұрыш, сәбіз және жасыл бұршақ қосылған жеңіл гарнир немесе негізгі ас.',
    descriptionRu:
        'Легкое блюдо из риса с болгарским перцем, морковью и зеленым горошком.',
    descriptionEn:
        'A light rice dish with bell pepper, carrot, and green peas.',
    ingredients: const [
      'Күріш',
      'Сәбіз',
      'Тәтті бұрыш',
      'Жасыл бұршақ',
      'Пияз',
      'Сарымсақ',
      'Зәйтүн майы',
    ],
    ingredientsRu: const [
      'Рис',
      'Морковь',
      'Болгарский перец',
      'Зеленый горошек',
      'Лук',
      'Чеснок',
      'Оливковое масло',
    ],
    ingredientsEn: const [
      'Rice',
      'Carrot',
      'Bell pepper',
      'Green peas',
      'Onion',
      'Garlic',
      'Olive oil',
    ],
    recognizedIngredients: const ['Күріш', 'Сәбіз', 'Тәтті бұрыш', 'Пияз'],
    recognizedIngredientsRu: const [
      'Рис',
      'Морковь',
      'Болгарский перец',
      'Лук'
    ],
    recognizedIngredientsEn: const ['Rice', 'Carrot', 'Bell pepper', 'Onion'],
    steps: const [
      'Күрішті жартылай дайын болғанша қайнатыңыз.',
      'Пияз бен сарымсақты майға қуырыңыз.',
      'Сәбіз, бұрыш және жасыл бұршақты қосып, 5 минут пісіріңіз.',
      'Күрішті араластырып, тағы 5 минут қыздырыңыз.',
    ],
    stepsRu: const [
      'Отварите рис до полуготовности.',
      'Обжарьте лук и чеснок в масле.',
      'Добавьте морковь, перец и зеленый горошек, готовьте 5 минут.',
      'Перемешайте с рисом и прогрейте еще 5 минут.',
    ],
    stepsEn: const [
      'Boil the rice until almost cooked.',
      'Saute the onion and garlic in oil.',
      'Add carrot, bell pepper, and peas and cook for 5 minutes.',
      'Fold in the rice and heat through for another 5 minutes.',
    ],
    cookingTimeMinutes: 25,
    servings: 3,
    rating: 4.4,
    imageUrl:
        'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=1200&q=80',
    language: 'kk',
    category: 'salads',
    cuisine: 'Үй асханасы',
    cuisineRu: 'Домашняя кухня',
    cuisineEn: 'Homestyle',
    difficulty: 'Жеңіл',
    difficultyRu: 'Легко',
    difficultyEn: 'Easy',
    createdAt: DateTime(2026, 5, 24),
  ),
  RecipeModel(
    id: 'recipe-lagman',
    title: 'Лағман',
    titleRu: 'Лагман',
    titleEn: 'Lagman',
    description:
        'Кеспе, сиыр еті және көкөніс соусымен дайындалатын қою тағам.',
    descriptionRu: 'Сытное блюдо из лапши, говядины и овощного соуса.',
    descriptionEn: 'A hearty noodle dish with beef and a rich vegetable sauce.',
    ingredients: const [
      'Кеспе',
      'Сиыр еті',
      'Пияз',
      'Сәбіз',
      'Тәтті бұрыш',
      'Қызанақ',
      'Сарымсақ',
    ],
    ingredientsRu: const [
      'Лапша',
      'Говядина',
      'Лук',
      'Морковь',
      'Болгарский перец',
      'Помидор',
      'Чеснок',
    ],
    ingredientsEn: const [
      'Noodles',
      'Beef',
      'Onion',
      'Carrot',
      'Bell pepper',
      'Tomato',
      'Garlic',
    ],
    recognizedIngredients: const ['Кеспе', 'Сиыр еті', 'Пияз', 'Қызанақ'],
    recognizedIngredientsRu: const ['Лапша', 'Говядина', 'Лук', 'Помидор'],
    recognizedIngredientsEn: const ['Noodles', 'Beef', 'Onion', 'Tomato'],
    steps: const [
      'Етті қуырып, пияз бен сәбізді қосыңыз.',
      'Бұрыш пен қызанақты салып, тұздықты қайнатыңыз.',
      'Кеспені бөлек пісіріңіз.',
      'Кеспенің үстіне ыстық соусты құйып ұсыныңыз.',
    ],
    stepsRu: const [
      'Обжарьте мясо и добавьте лук с морковью.',
      'Добавьте перец и томаты, затем доведите соус до готовности.',
      'Отдельно отварите лапшу.',
      'Подавайте лапшу, залив горячим соусом.',
    ],
    stepsEn: const [
      'Brown the meat and add onion and carrot.',
      'Add bell pepper and tomato and simmer the sauce.',
      'Cook the noodles separately.',
      'Serve the noodles topped with the hot sauce.',
    ],
    cookingTimeMinutes: 50,
    servings: 4,
    rating: 4.8,
    imageUrl:
        'https://images.unsplash.com/photo-1617093727343-374698b1b08d?auto=format&fit=crop&w=1200&q=80',
    language: 'kk',
    category: 'traditional',
    cuisine: 'Орталық Азия',
    cuisineRu: 'Центральная Азия',
    cuisineEn: 'Central Asian',
    difficulty: 'Орташа',
    difficultyRu: 'Средне',
    difficultyEn: 'Medium',
    createdAt: DateTime(2026, 5, 24),
  ),
];
