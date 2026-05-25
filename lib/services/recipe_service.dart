import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/recipe_model.dart';
import '../models/scan_history_model.dart';
import '../models/shopping_item_model.dart';
import '../models/subscription_model.dart';
import '../utils/recipe_image_catalog.dart';
import 'app_runtime.dart';
import 'auth_service.dart';
import 'recipe_recommendation_service.dart';

class RecipeService {
  final RecipeRecommendationService _recommendationService =
      const RecipeRecommendationService();

  static final StreamController<List<RecipeModel>> _demoRecipesController =
      StreamController<List<RecipeModel>>.broadcast();
  static final StreamController<List<ShoppingItemModel>>
      _demoShoppingController =
      StreamController<List<ShoppingItemModel>>.broadcast();
  static final StreamController<List<ScanHistoryModel>> _demoHistoryController =
      StreamController<List<ScanHistoryModel>>.broadcast();

  static final List<RecipeModel> _demoRecipes = [
    RecipeModel(
      id: 'demo-recipe-1',
      ownerId: 'demo-user',
      title: 'Бешбармақ',
      titleRu: 'Бешбармак',
      titleEn: 'Beshbarmak',
      description: 'Дәстүрлі қазақша тағам, отбасы дастарханына арналған.',
      descriptionRu: 'Традиционное казахское блюдо для семейного дастархана.',
      descriptionEn: 'A traditional Kazakh dish for a family table.',
      ingredients: const [
        'Жылқы еті - 500 г',
        'Қамыр - 300 г',
        'Пияз - 2 дана',
      ],
      ingredientsRu: const [
        'Конина - 500 г',
        'Тесто - 300 г',
        'Лук - 2 шт',
      ],
      ingredientsEn: const [
        'Horse meat - 500 g',
        'Dough - 300 g',
        'Onion - 2 pcs',
      ],
      recognizedIngredients: const ['Ет', 'Пияз', 'Қамыр'],
      recognizedIngredientsRu: const ['Мясо', 'Лук', 'Тесто'],
      recognizedIngredientsEn: const ['Meat', 'Onion', 'Dough'],
      steps: const [
        'Етті қайнатып, жұмсарғанша пісіріңіз.',
        'Қамырды жайып, төртбұрыштап кесіңіз.',
        'Қамырды сорпада қайнатып, етпен бірге ұсыныңыз.',
      ],
      stepsRu: const [
        'Отварите мясо до мягкости.',
        'Раскатайте тесто и нарежьте квадратами.',
        'Отварите тесто в бульоне и подавайте вместе с мясом.',
      ],
      stepsEn: const [
        'Boil the meat until tender.',
        'Roll out the dough and cut it into squares.',
        'Cook the dough in broth and serve with the meat.',
      ],
      cookingTimeMinutes: 90,
      servings: 5,
      rating: 5,
      isFavorite: true,
      imageUrl: RecipeImageCatalog.imageForRecipe(
        id: 'recipe-beshbarmak',
        title: 'Бешбармақ',
        titleRu: 'Бешбармак',
        titleEn: 'Beshbarmak',
      ),
      missingIngredients: const ['Жуа', 'Қара бұрыш'],
      missingIngredientsRu: const ['Зеленый лук', 'Черный перец'],
      missingIngredientsEn: const ['Green onion', 'Black pepper'],
      language: 'kk',
      cuisine: 'Kazakh',
      cuisineRu: 'Казахская',
      cuisineEn: 'Kazakh',
      difficulty: 'Medium',
      difficultyRu: 'Средне',
      difficultyEn: 'Medium',
      nutritionSummary: 'Белокқа бай, 620 ккал шамасында.',
      nutritionSummaryRu: 'Богато белком, около 620 ккал.',
      nutritionSummaryEn: 'Rich in protein, about 620 kcal.',
      partnerReferralUrl: 'https://magnum.kz/',
      createdAt: DateTime(2026, 5, 15),
    ),
    RecipeModel(
      id: 'demo-recipe-2',
      ownerId: 'demo-user',
      title: 'Көкөніс бұқпасы',
      titleRu: 'Овощное рагу',
      titleEn: 'Vegetable Stew',
      description: 'Жеңіл кешкі асқа арналған пайдалы бұқпа.',
      descriptionRu: 'Полезное рагу для легкого ужина.',
      descriptionEn: 'A wholesome stew for a light dinner.',
      ingredients: const [
        'Картоп - 4 дана',
        'Сәбіз - 1 дана',
        'Қызанақ - 2 дана',
      ],
      ingredientsRu: const [
        'Картофель - 4 шт',
        'Морковь - 1 шт',
        'Помидор - 2 шт',
      ],
      ingredientsEn: const [
        'Potato - 4 pcs',
        'Carrot - 1 pc',
        'Tomato - 2 pcs',
      ],
      recognizedIngredients: const ['Картоп', 'Сәбіз', 'Қызанақ'],
      recognizedIngredientsRu: const ['Картофель', 'Морковь', 'Помидор'],
      recognizedIngredientsEn: const ['Potato', 'Carrot', 'Tomato'],
      steps: const [
        'Көкөністерді тураңыз.',
        'Табада 5 минут қуырыңыз.',
        'Аздап су құйып, 20 минут бұқтырыңыз.',
      ],
      stepsRu: const [
        'Нарежьте овощи.',
        'Обжарьте их на сковороде 5 минут.',
        'Добавьте немного воды и тушите 20 минут.',
      ],
      stepsEn: const [
        'Chop the vegetables.',
        'Saute them in a pan for 5 minutes.',
        'Add a little water and simmer for 20 minutes.',
      ],
      cookingTimeMinutes: 30,
      servings: 3,
      rating: 4,
      isFavorite: false,
      imageUrl: RecipeImageCatalog.imageForRecipe(
        id: 'recipe-vegetable-salad',
        title: 'Көкөніс бұқпасы',
        titleRu: 'Овощное рагу',
        titleEn: 'Vegetable Stew',
      ),
      missingIngredients: const ['Тұз'],
      missingIngredientsRu: const ['Соль'],
      missingIngredientsEn: const ['Salt'],
      language: 'kk',
      cuisine: 'Home',
      cuisineRu: 'Домашняя',
      cuisineEn: 'Homestyle',
      difficulty: 'Easy',
      difficultyRu: 'Легко',
      difficultyEn: 'Easy',
      nutritionSummary: 'Көкөніс талшығы көп, 310 ккал шамасында.',
      nutritionSummaryRu: 'Много клетчатки, около 310 ккал.',
      nutritionSummaryEn: 'High in fiber, about 310 kcal.',
      partnerReferralUrl: 'https://small.kz/',
      createdAt: DateTime(2026, 5, 14),
    ),
  ];

  static final List<ShoppingItemModel> _demoShoppingItems = [
    ShoppingItemModel(
      id: 'shop-1',
      uid: 'demo-user',
      title: 'Қара бұрыш',
      category: 'grocery',
      quantity: '1 пакет',
      partnerName: 'Magnum',
      referralUrl: 'https://magnum.kz/',
      createdAt: DateTime(2026, 5, 15),
    ),
    ShoppingItemModel(
      id: 'shop-2',
      uid: 'demo-user',
      title: 'Жуа',
      category: 'vegetables',
      quantity: '1 бума',
      partnerName: 'Small',
      referralUrl: 'https://small.kz/',
      createdAt: DateTime(2026, 5, 15),
    ),
  ];

  static final List<ScanHistoryModel> _demoHistory = [
    ScanHistoryModel(
      id: 'scan-1',
      uid: 'demo-user',
      imageUrl: null,
      ingredients: const ['Ет', 'Пияз', 'Қамыр'],
      generatedRecipeIds: const ['demo-recipe-1'],
      language: 'kk',
      createdAt: DateTime(2026, 5, 15),
    ),
  ];

  // ignore: unused_field
  static final List<RecipeModel> _mealRecommendations = [
    _presetRecipe(
      id: 'preset-plov',
      category: 'traditional',
      title: 'Палау',
      titleRu: 'Плов',
      titleEn: 'Plov',
      description: 'Күріш, сәбіз және ет қосылған тойымды негізгі ас.',
      ingredients: ['Күріш', 'Сәбіз', 'Пияз', 'Ет', 'Сарымсақ'],
      steps: [
        'Ет пен пиязды қуырыңыз.',
        'Сәбізді қосып жұмсартыңыз.',
        'Күріш пен суды құйып, баяу пісіріңіз.',
      ],
      cuisine: 'Kazakh',
      cookingTimeMinutes: 55,
      servings: 5,
    ),
    _presetRecipe(
      id: 'preset-borscht',
      category: 'soups',
      title: 'Борщ',
      titleRu: 'Борщ',
      titleEn: 'Borscht',
      description: 'Қызылша мен қырыққабат қосылған қою сорпа.',
      ingredients: ['Қызылша', 'Қырыққабат', 'Картоп', 'Сәбіз', 'Пияз'],
      steps: [
        'Көкөністерді турап дайындаңыз.',
        'Сорпаға біртіндеп қосып қайнатыңыз.',
        'Қаймақпен ұсыныңыз.',
      ],
      cuisine: 'Slavic',
      cookingTimeMinutes: 50,
      servings: 4,
    ),
    _presetRecipe(
      id: 'preset-pizza',
      category: 'fast_food',
      title: 'Пицца',
      titleRu: 'Пицца',
      titleEn: 'Pizza',
      description: 'Үй жағдайында дайындалатын ірімшік пен тұздыққа бай пицца.',
      ingredients: ['Ірімшік', 'Ұн', 'Томат тұздығы', 'Саңырауқұлақ', 'Зәйтүн'],
      steps: [
        'Қамырды жайыңыз.',
        'Тұздық пен салмаларды жағыңыз.',
        'Пеште 15 минут пісіріңіз.',
      ],
      cuisine: 'Italian',
      cookingTimeMinutes: 35,
      servings: 4,
    ),
    _presetRecipe(
      id: 'preset-pasta',
      category: 'european',
      title: 'Кремді паста',
      titleRu: 'Паста в сливочном соусе',
      titleEn: 'Creamy Pasta',
      description: 'Кілегей мен ірімшік қосылған жұмсақ паста.',
      ingredients: ['Паста', 'Ірімшік', 'Кілегей', 'Сарымсақ', 'Сары май'],
      steps: [
        'Пастаны қайнатыңыз.',
        'Тұздықты дайындап, пастамен араластырыңыз.',
        'Ірімшік сеуіп ұсыныңыз.',
      ],
      cuisine: 'Italian',
      cookingTimeMinutes: 25,
      servings: 3,
    ),
    _presetRecipe(
      id: 'preset-fruit-salad',
      category: 'desserts',
      title: 'Жеміс салаты',
      titleRu: 'Фруктовый салат',
      titleEn: 'Fruit Salad',
      description: 'Жаңа жемістерден жасалатын жеңіл десерт.',
      ingredients: ['Алма', 'Банан', 'Киви', 'Апельсин', 'Жүзім'],
      steps: [
        'Жемістерді бірдей етіп тураңыз.',
        'Лайм шырынын тамызыңыз.',
        'Салқын күйде беріңіз.',
      ],
      cuisine: 'Fresh',
      cookingTimeMinutes: 10,
      servings: 2,
    ),
    _presetRecipe(
      id: 'preset-omelette',
      category: 'breakfast',
      title: 'Омлет',
      titleRu: 'Омлет',
      titleEn: 'Omelette',
      description: 'Таңғы асқа арналған жұмсақ омлет.',
      ingredients: ['Жұмыртқа', 'Сүт', 'Ірімшік', 'Сары май', 'Қызанақ'],
      steps: [
        'Жұмыртқаны сүтпен араластырыңыз.',
        'Табаға құйып, жайлап қуырыңыз.',
        'Ірімшік қосып бүктеңіз.',
      ],
      cuisine: 'Breakfast',
      cookingTimeMinutes: 12,
      servings: 2,
    ),
    _presetRecipe(
      id: 'preset-caesar',
      category: 'salads',
      title: 'Цезарь салаты',
      titleRu: 'Салат Цезарь',
      titleEn: 'Caesar Salad',
      description: 'Қытырлақ салат пен тауық еті қосылған классика.',
      ingredients: [
        'Тауық еті',
        'Латук',
        'Крутоны',
        'Пармезан',
        'Цезарь соусы'
      ],
      steps: [
        'Тауық етін қуырыңыз.',
        'Салатты турап араластырыңыз.',
        'Соус пен пармезан қосыңыз.',
      ],
      cuisine: 'Salad',
      cookingTimeMinutes: 20,
      servings: 2,
    ),
    _presetRecipe(
      id: 'preset-pancakes',
      category: 'breakfast',
      title: 'Құймақ',
      titleRu: 'Блины',
      titleEn: 'Pancakes',
      description: 'Бал мен жеміске жақсы үйлесетін құймақтар.',
      ingredients: ['Ұн', 'Жұмыртқа', 'Сүт', 'Қант', 'Сары май'],
      steps: [
        'Қамырды араластырыңыз.',
        'Табаға жұқалап құйып пісіріңіз.',
        'Бал не тосаппен ұсыныңыз.',
      ],
      cuisine: 'Breakfast',
      cookingTimeMinutes: 18,
      servings: 3,
    ),
    _presetRecipe(
      id: 'preset-lagman',
      category: 'traditional',
      title: 'Лағман',
      titleRu: 'Лагман',
      titleEn: 'Lagman',
      description: 'Кеспе мен көкөніске бай дәстүрлі тағам.',
      ingredients: ['Кеспе', 'Сиыр еті', 'Бұрыш', 'Пияз', 'Қызанақ'],
      steps: [
        'Ет пен көкөністі қуырыңыз.',
        'Тұздықты бұқтырыңыз.',
        'Кеспемен бірге беріңіз.',
      ],
      cuisine: 'Central Asian',
      cookingTimeMinutes: 45,
      servings: 4,
    ),
    _presetRecipe(
      id: 'preset-manty',
      category: 'traditional',
      title: 'Манты',
      titleRu: 'Манты',
      titleEn: 'Manty',
      description: 'Булап пісірілетін шырынды манты.',
      ingredients: ['Ұн', 'Ет', 'Пияз', 'Қара бұрыш', 'Су'],
      steps: [
        'Қамыр илеп, салманы дайындаңыз.',
        'Манты пішіндеп жабыңыз.',
        'Булап 40 минут пісіріңіз.',
      ],
      cuisine: 'Central Asian',
      cookingTimeMinutes: 70,
      servings: 6,
    ),
    _presetRecipe(
      id: 'preset-fried-rice',
      category: 'fast_food',
      title: 'Қуырылған күріш',
      titleRu: 'Жареный рис',
      titleEn: 'Fried Rice',
      description: 'Жылдам әзірленетін күріш тағамы.',
      ingredients: ['Күріш', 'Жұмыртқа', 'Сәбіз', 'Жасыл пияз', 'Соя соусы'],
      steps: [
        'Көкөністі қуырыңыз.',
        'Күріш пен жұмыртқаны қосыңыз.',
        'Соя соусымен араластырыңыз.',
      ],
      cuisine: 'Asian',
      cookingTimeMinutes: 20,
      servings: 3,
    ),
    _presetRecipe(
      id: 'preset-shashlik',
      category: 'traditional',
      title: 'Шашлық',
      titleRu: 'Шашлык',
      titleEn: 'Shashlik',
      description: 'Маринадталған еттен жасалатын классикалық ас.',
      ingredients: ['Ет', 'Пияз', 'Сірке суы', 'Дәмдеуіш', 'Томат соусы'],
      steps: [
        'Етті маринадтаңыз.',
        'Істікке тізіңіз.',
        'Отта қуырып пісіріңіз.',
      ],
      cuisine: 'Grill',
      cookingTimeMinutes: 50,
      servings: 5,
    ),
    _presetRecipe(
      id: 'preset-ramen',
      category: 'soups',
      title: 'Рамен',
      titleRu: 'Рамен',
      titleEn: 'Ramen',
      description: 'Кеспе мен сорпаға бай азиялық рамен.',
      ingredients: [
        'Кеспе',
        'Жұмыртқа',
        'Тауық сорпасы',
        'Жасыл пияз',
        'Соя соусы'
      ],
      steps: [
        'Сорпаны қайнатыңыз.',
        'Кеспені бөлек пісіріңіз.',
        'Барлығын бірге жинап беріңіз.',
      ],
      cuisine: 'Japanese',
      cookingTimeMinutes: 30,
      servings: 2,
    ),
    _presetRecipe(
      id: 'preset-greek-salad',
      category: 'salads',
      title: 'Грек салаты',
      titleRu: 'Греческий салат',
      titleEn: 'Greek Salad',
      description: 'Көкөніс пен фетаға бай сергітетін салат.',
      ingredients: ['Қияр', 'Қызанақ', 'Фета', 'Зәйтүн', 'Пияз'],
      steps: [
        'Көкөністерді тураңыз.',
        'Фета мен зәйтүн қосыңыз.',
        'Зәйтүн майымен араластырыңыз.',
      ],
      cuisine: 'Mediterranean',
      cookingTimeMinutes: 12,
      servings: 2,
    ),
    _presetRecipe(
      id: 'preset-burger',
      category: 'fast_food',
      title: 'Бургер',
      titleRu: 'Бургер',
      titleEn: 'Burger',
      description: 'Үй бургеріне арналған классикалық жинақ.',
      ingredients: ['Булочка', 'Фарш', 'Ірімшік', 'Салат', 'Томат соусы'],
      steps: [
        'Котлетаны қуырыңыз.',
        'Булочканы қыздырыңыз.',
        'Барлығын қабаттап жинаңыз.',
      ],
      cuisine: 'American',
      cookingTimeMinutes: 25,
      servings: 2,
    ),
    _presetRecipe(
      id: 'preset-shakshuka',
      category: 'breakfast',
      title: 'Шакшука',
      titleRu: 'Шакшука',
      titleEn: 'Shakshuka',
      description: 'Томат тұздығындағы жұмыртқа.',
      ingredients: ['Жұмыртқа', 'Қызанақ', 'Пияз', 'Бұрыш', 'Сарымсақ'],
      steps: [
        'Көкөністі қуырыңыз.',
        'Томат тұздығын қайнатыңыз.',
        'Жұмыртқаны жарып, қақпақпен пісіріңіз.',
      ],
      cuisine: 'Middle Eastern',
      cookingTimeMinutes: 18,
      servings: 2,
    ),
    _presetRecipe(
      id: 'preset-chicken-soup',
      category: 'soups',
      title: 'Тауық сорпасы',
      titleRu: 'Куриный суп',
      titleEn: 'Chicken Soup',
      description: 'Жеңіл әрі жайлы тауық сорпасы.',
      ingredients: ['Тауық еті', 'Кеспе', 'Сәбіз', 'Картоп', 'Пияз'],
      steps: [
        'Тауықты қайнатып сорпа дайындаңыз.',
        'Көкөніс пен кеспе қосыңыз.',
        'Жұмсарғанша пісіріңіз.',
      ],
      cuisine: 'Home',
      cookingTimeMinutes: 40,
      servings: 4,
    ),
    _presetRecipe(
      id: 'preset-sushi-bowl',
      category: 'european',
      title: 'Суши боул',
      titleRu: 'Суши боул',
      titleEn: 'Sushi Bowl',
      description: 'Суши дәмін жеңіл форматта беретін боул.',
      ingredients: ['Күріш', 'Лосось', 'Қияр', 'Авокадо', 'Нори'],
      steps: [
        'Күрішті дайындаңыз.',
        'Қоспаларды тураңыз.',
        'Боулға қабаттап салыңыз.',
      ],
      cuisine: 'Japanese',
      cookingTimeMinutes: 25,
      servings: 2,
    ),
    _presetRecipe(
      id: 'preset-tacos',
      category: 'fast_food',
      title: 'Тако',
      titleRu: 'Тако',
      titleEn: 'Tacos',
      description: 'Мексикалық тез тағам.',
      ingredients: ['Тортилья', 'Фарш', 'Қызанақ', 'Салат', 'Ірімшік'],
      steps: [
        'Фаршты дәмдеуішпен қуырыңыз.',
        'Тортильяны жылытыңыз.',
        'Ішін салмамен толтырыңыз.',
      ],
      cuisine: 'Mexican',
      cookingTimeMinutes: 20,
      servings: 3,
    ),
    _presetRecipe(
      id: 'preset-risotto',
      category: 'european',
      title: 'Саңырауқұлақ ризоттосы',
      titleRu: 'Грибное ризотто',
      titleEn: 'Mushroom Risotto',
      description: 'Кремді текстурасы бар италиялық ризотто.',
      ingredients: [
        'Арборио күріші',
        'Саңырауқұлақ',
        'Пармезан',
        'Сорпа',
        'Пияз'
      ],
      steps: [
        'Пиязды қуырыңыз.',
        'Күрішке сорпаны біртіндеп құйыңыз.',
        'Саңырауқұлақ пен пармезан қосыңыз.',
      ],
      cuisine: 'Italian',
      cookingTimeMinutes: 35,
      servings: 3,
    ),
    _presetRecipe(
      id: 'preset-mac-cheese',
      category: 'european',
      title: 'Mac and Cheese',
      titleRu: 'Мак энд чиз',
      titleEn: 'Mac and Cheese',
      description: 'Ірімшікке бай жайлы тағам.',
      ingredients: ['Макарон', 'Чеддер', 'Сүт', 'Сары май', 'Ұн'],
      steps: [
        'Макаронды қайнатыңыз.',
        'Ірімшік соусын дайындаңыз.',
        'Барлығын араластырып беріңіз.',
      ],
      cuisine: 'American',
      cookingTimeMinutes: 22,
      servings: 3,
    ),
    _presetRecipe(
      id: 'preset-kebab',
      category: 'traditional',
      title: 'Кебаб',
      titleRu: 'Кебаб',
      titleEn: 'Kebab',
      description: 'Хош иісті гриль кебабы.',
      ingredients: ['Фарш', 'Пияз', 'Кинза', 'Дәмдеуіш', 'Лаваш'],
      steps: [
        'Фаршты дәмдеңіз.',
        'Шампурға ораңыз.',
        'Грильде пісіріңіз.',
      ],
      cuisine: 'Grill',
      cookingTimeMinutes: 30,
      servings: 4,
    ),
  ];

  final _authService = AuthService();
  final _uuid = const Uuid();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Future<String> saveRecipe(String uid, RecipeModel recipe) async {
    final recipeToSave = recipe.copyWith(ownerId: uid);

    if (!AppRuntime.isFirebaseEnabled) {
      _demoRecipes.removeWhere((item) => item.id == recipeToSave.id);
      _demoRecipes.add(recipeToSave);
      _emitDemoRecipes();
      return recipeToSave.id;
    }

    await _firestore
        .collection('recipes')
        .doc(recipeToSave.id)
        .set(recipeToSave.toMap(), SetOptions(merge: true));
    return recipeToSave.id;
  }

  Stream<List<RecipeModel>> getUserRecipes(String uid) {
    if (!AppRuntime.isFirebaseEnabled) {
      return _demoRecipeStream((items) => _sortedRecipes(items));
    }

    return _firestore
        .collection('recipes')
        .where('ownerId', isEqualTo: uid)
        .snapshots()
        .map(
          (snapshot) => _sortedRecipes(
            snapshot.docs
                .map((doc) => RecipeModel.fromMap(doc.data(), doc.id))
                .toList(),
          ),
        );
  }

  Stream<List<RecipeModel>> getFavoriteRecipes(String uid) {
    if (!AppRuntime.isFirebaseEnabled) {
      return _demoRecipeStream(
        (items) => _sortedRecipes(
          items.where((recipe) => recipe.isFavorite).toList(),
        ),
      );
    }

    return _firestore
        .collection('favorites')
        .doc(uid)
        .collection('recipes')
        .snapshots()
        .asyncMap((snapshot) async {
      final recipeIds = snapshot.docs
          .map((doc) => doc.data()['recipeId']?.toString())
          .whereType<String>()
          .toList();

      if (recipeIds.isEmpty) return <RecipeModel>[];

      final futures = recipeIds.map(
        (recipeId) => _firestore.collection('recipes').doc(recipeId).get(),
      );
      final docs = await Future.wait(futures);

      return _sortedRecipes(
        docs.where((doc) => doc.exists && doc.data() != null).map((doc) {
          final recipe = RecipeModel.fromMap(doc.data()!, doc.id);
          return recipe.copyWith(isFavorite: true);
        }).toList(),
      );
    });
  }

  Future<RecipeModel?> getRecipe(String uid, String recipeId) async {
    if (!AppRuntime.isFirebaseEnabled) {
      try {
        return _demoRecipes.firstWhere((recipe) => recipe.id == recipeId);
      } catch (_) {
        return null;
      }
    }

    final doc = await _firestore.collection('recipes').doc(recipeId).get();
    if (!doc.exists || doc.data() == null) return null;
    return RecipeModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> toggleFavorite(
      String uid, String recipeId, bool isFavorite) async {
    final recipe = await getRecipe(uid, recipeId);
    if (recipe == null) return;
    await setFavorite(uid: uid, recipe: recipe, isFavorite: isFavorite);
  }

  Future<void> setFavorite({
    required String uid,
    required RecipeModel recipe,
    required bool isFavorite,
  }) async {
    if (!AppRuntime.isFirebaseEnabled) {
      final index = _demoRecipes.indexWhere((item) => item.id == recipe.id);
      if (index == -1) return;
      final wasFavorite = _demoRecipes[index].isFavorite;
      _demoRecipes[index] =
          _demoRecipes[index].copyWith(isFavorite: isFavorite);
      _emitDemoRecipes();
      if (wasFavorite != isFavorite) {
        await _authService.updateFavoritesCount(uid, isFavorite ? 1 : -1);
      }
      return;
    }

    final favoriteRef = _firestore
        .collection('favorites')
        .doc(uid)
        .collection('recipes')
        .doc(recipe.id);

    if (isFavorite) {
      await favoriteRef.set({
        'recipeId': recipe.id,
        'ownerId': uid,
        'title': recipe.title,
        'titleRu': recipe.titleRu,
        'imageUrl': recipe.imageUrl,
        'createdAt': DateTime.now().toIso8601String(),
      });
      await _authService.updateFavoritesCount(uid, 1);
    } else {
      await favoriteRef.delete();
      await _authService.updateFavoritesCount(uid, -1);
    }

    await _firestore.collection('recipes').doc(recipe.id).set({
      'isFavorite': isFavorite,
      'updatedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> rateRecipe(String uid, String recipeId, double rating) async {
    if (!AppRuntime.isFirebaseEnabled) {
      final index = _demoRecipes.indexWhere((recipe) => recipe.id == recipeId);
      if (index == -1) return;
      _demoRecipes[index] = _demoRecipes[index].copyWith(rating: rating);
      _emitDemoRecipes();
      return;
    }

    await _firestore.collection('recipes').doc(recipeId).set({
      'rating': rating,
      'updatedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> updateRecipe(
    String uid,
    String recipeId,
    Map<String, dynamic> data,
  ) async {
    if (!AppRuntime.isFirebaseEnabled) {
      final index = _demoRecipes.indexWhere((recipe) => recipe.id == recipeId);
      if (index == -1) return;
      _demoRecipes[index] = _demoRecipes[index].copyWith(
        title: data['title']?.toString(),
        titleRu: data['titleRu']?.toString(),
        description: data['description']?.toString(),
        rating: (data['rating'] as num?)?.toDouble(),
        isFavorite: data['isFavorite'] as bool?,
        imageUrl: data['imageUrl']?.toString(),
        nutritionSummary: data['nutritionSummary']?.toString(),
      );
      _emitDemoRecipes();
      return;
    }

    await _firestore.collection('recipes').doc(recipeId).set(
        {...data, 'updatedAt': DateTime.now().toIso8601String()},
        SetOptions(merge: true));
  }

  Future<void> deleteRecipe(String uid, String recipeId) async {
    if (!AppRuntime.isFirebaseEnabled) {
      _demoRecipes.removeWhere((recipe) => recipe.id == recipeId);
      _emitDemoRecipes();
      return;
    }

    await _firestore.collection('recipes').doc(recipeId).delete();
    await _firestore
        .collection('favorites')
        .doc(uid)
        .collection('recipes')
        .doc(recipeId)
        .delete()
        .catchError((_) {});
  }

  Future<List<String>> getShoppingList(String uid) async {
    final items = await getShoppingListItems(uid).first;
    return items.map((item) => item.title).toList();
  }

  Stream<List<ShoppingItemModel>> getShoppingListItems(String uid) {
    if (!AppRuntime.isFirebaseEnabled) {
      return Stream<List<ShoppingItemModel>>.multi((controller) {
        controller.add(_sortedShoppingItems());
        final subscription = _demoShoppingController.stream.listen(
          (_) => controller.add(_sortedShoppingItems()),
          onError: controller.addError,
        );
        controller.onCancel = subscription.cancel;
      });
    }

    return _firestore
        .collection('shopping_lists')
        .doc(uid)
        .collection('items')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ShoppingItemModel.fromMap(doc.data(), doc.id))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        );
  }

  Future<void> addMissingIngredientsToShoppingList({
    required String uid,
    required RecipeModel recipe,
    required List<String> ingredients,
  }) async {
    if (ingredients.isEmpty) return;

    if (!AppRuntime.isFirebaseEnabled) {
      for (final ingredient in ingredients) {
        _demoShoppingItems.add(
          ShoppingItemModel(
            id: _uuid.v4(),
            uid: uid,
            title: ingredient,
            recipeId: recipe.id,
            partnerName: 'Magnum',
            referralUrl: buildPartnerReferralUrl(ingredients),
            createdAt: DateTime.now(),
          ),
        );
      }
      _emitShoppingItems();
      return;
    }

    final batch = _firestore.batch();
    final itemsRef =
        _firestore.collection('shopping_lists').doc(uid).collection('items');

    for (final ingredient in ingredients) {
      final itemRef = itemsRef.doc();
      final item = ShoppingItemModel(
        id: itemRef.id,
        uid: uid,
        title: ingredient,
        recipeId: recipe.id,
        partnerName: 'Magnum',
        referralUrl:
            recipe.partnerReferralUrl ?? buildPartnerReferralUrl(ingredients),
        createdAt: DateTime.now(),
      );
      batch.set(itemRef, item.toMap());
    }

    await batch.commit();
  }

  Future<void> addManualShoppingItem({
    required String uid,
    required String title,
    String category = 'other',
    String quantity = '',
  }) async {
    final item = ShoppingItemModel(
      id: _uuid.v4(),
      uid: uid,
      title: title,
      category: category,
      quantity: quantity,
      partnerName: 'Magnum',
      referralUrl: buildPartnerReferralUrl([title]),
      createdAt: DateTime.now(),
    );

    if (!AppRuntime.isFirebaseEnabled) {
      _demoShoppingItems.add(item);
      _emitShoppingItems();
      return;
    }

    await _firestore
        .collection('shopping_lists')
        .doc(uid)
        .collection('items')
        .doc(item.id)
        .set(item.toMap());
  }

  Future<void> updateShoppingItem(ShoppingItemModel item) async {
    if (!AppRuntime.isFirebaseEnabled) {
      final index =
          _demoShoppingItems.indexWhere((entry) => entry.id == item.id);
      if (index == -1) return;
      _demoShoppingItems[index] = item;
      _emitShoppingItems();
      return;
    }

    await _firestore
        .collection('shopping_lists')
        .doc(item.uid)
        .collection('items')
        .doc(item.id)
        .set(item.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteShoppingItem({
    required String uid,
    required String itemId,
  }) async {
    if (!AppRuntime.isFirebaseEnabled) {
      _demoShoppingItems.removeWhere((entry) => entry.id == itemId);
      _emitShoppingItems();
      return;
    }

    await _firestore
        .collection('shopping_lists')
        .doc(uid)
        .collection('items')
        .doc(itemId)
        .delete();
  }

  Stream<List<ScanHistoryModel>> getScanHistory(String uid) {
    if (!AppRuntime.isFirebaseEnabled) {
      return Stream<List<ScanHistoryModel>>.multi((controller) {
        controller.add(_sortedHistoryItems());
        final subscription = _demoHistoryController.stream.listen(
          (_) => controller.add(_sortedHistoryItems()),
          onError: controller.addError,
        );
        controller.onCancel = subscription.cancel;
      });
    }

    return _firestore
        .collection('scan_history')
        .doc(uid)
        .collection('items')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ScanHistoryModel.fromMap(doc.data(), doc.id))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        );
  }

  Future<void> recordScanHistory({
    required String uid,
    required List<String> ingredients,
    required String language,
    String? imageUrl,
    List<String> generatedRecipeIds = const [],
  }) async {
    final item = ScanHistoryModel(
      id: _uuid.v4(),
      uid: uid,
      imageUrl: imageUrl,
      ingredients: ingredients,
      generatedRecipeIds: generatedRecipeIds,
      language: language,
      createdAt: DateTime.now(),
    );

    if (!AppRuntime.isFirebaseEnabled) {
      _demoHistory.insert(0, item);
      _emitHistoryItems();
      return;
    }

    await _firestore
        .collection('scan_history')
        .doc(uid)
        .collection('items')
        .doc(item.id)
        .set(item.toMap());
  }

  Future<SubscriptionModel> getSubscription(String uid) async {
    if (!AppRuntime.isFirebaseEnabled) {
      return SubscriptionModel(
        uid: uid,
        plan: _authService.isDemoMode ? 'free' : 'premium',
        isPremium: _authService.isDemoMode ? false : true,
        pricePerMonth: _authService.isDemoMode ? 0 : 2.99,
        status: 'active',
        startedAt: DateTime.now(),
      );
    }

    final doc = await _firestore.collection('subscriptions').doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      return SubscriptionModel(uid: uid, startedAt: DateTime.now());
    }
    return SubscriptionModel.fromMap(doc.data()!, uid);
  }

  Future<void> updateSubscription({
    required String uid,
    required bool isPremium,
    String subscriptionType = 'monthly',
    double pricePerMonth = 2.99,
  }) async {
    if (!AppRuntime.isFirebaseEnabled) {
      await _authService.upgradeToPremium(
        uid,
        subscriptionType: subscriptionType,
        pricePerMonth: pricePerMonth,
      );
      return;
    }

    final startedAt = DateTime.now();
    await _firestore.collection('subscriptions').doc(uid).set(
          SubscriptionModel(
            uid: uid,
            plan: isPremium ? subscriptionType : 'free',
            isPremium: isPremium,
            pricePerMonth: isPremium ? pricePerMonth : 0,
            status: 'active',
            startedAt: startedAt,
            expiresAt: isPremium
                ? (subscriptionType == 'yearly'
                    ? startedAt.add(const Duration(days: 365))
                    : startedAt.add(const Duration(days: 30)))
                : null,
          ).toMap(),
          SetOptions(merge: true),
        );

    if (isPremium) {
      await _authService.upgradeToPremium(
        uid,
        subscriptionType: subscriptionType,
        pricePerMonth: pricePerMonth,
      );
    }
  }

  List<RecipeModel> getMealRecommendations({
    required String language,
    String category = 'all',
  }) {
    return _recommendationService.catalog(
      language: language,
      category: category,
    );
  }

  List<RecipeRecommendation> getRecommendationsForIngredients({
    required List<String> ingredients,
    required String language,
    String category = 'all',
    int limit = 5,
  }) {
    return _recommendationService.recommendRecipes(
      ingredients: ingredients,
      language: language,
      category: category,
      limit: limit,
    );
  }

  Future<RecipeModel> createRecipeFromRecommendation({
    required String uid,
    required RecipeModel recipe,
    required List<String> detectedIngredients,
    required String language,
    String? scanImageUrl,
  }) async {
    final userRecipe = _recommendationService.createUserRecipeFromRecommendation(
      recipe: recipe,
      uid: uid,
      language: language,
      detectedIngredients: detectedIngredients,
      scanImageUrl: scanImageUrl,
      id: const Uuid().v4(),
    ).copyWith(
      partnerReferralUrl: buildPartnerReferralUrl(
        recipe.localizedMissingIngredients(language) ?? const [],
      ),
    );

    await saveRecipe(uid, userRecipe);
    return userRecipe;
  }

  String buildPartnerReferralUrl(List<String> missingIngredients) {
    final query = missingIngredients.join(',').replaceAll(' ', '+');
    return 'https://magnum.kz/catalog/search?q=$query';
  }

  Stream<List<RecipeModel>> _demoRecipeStream(
    List<RecipeModel> Function(List<RecipeModel>) builder,
  ) {
    return Stream<List<RecipeModel>>.multi((controller) {
      controller.add(builder(List<RecipeModel>.from(_demoRecipes)));
      final subscription = _demoRecipesController.stream.listen(
        (items) => controller.add(builder(items)),
        onError: controller.addError,
      );
      controller.onCancel = subscription.cancel;
    });
  }

  static List<RecipeModel> _sortedRecipes(List<RecipeModel> recipes) {
    final items = List<RecipeModel>.from(recipes);
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  static List<ShoppingItemModel> _sortedShoppingItems() {
    final items = List<ShoppingItemModel>.from(_demoShoppingItems);
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  static List<ScanHistoryModel> _sortedHistoryItems() {
    final items = List<ScanHistoryModel>.from(_demoHistory);
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  static void _emitDemoRecipes() {
    _demoRecipesController.add(_sortedRecipes(_demoRecipes));
  }

  static void _emitShoppingItems() {
    _demoShoppingController.add(_sortedShoppingItems());
  }

  static void _emitHistoryItems() {
    _demoHistoryController.add(_sortedHistoryItems());
  }

  static RecipeModel _presetRecipe({
    required String id,
    required String category,
    required String title,
    required String titleRu,
    required String titleEn,
    required String description,
    required List<String> ingredients,
    required List<String> steps,
    required String cuisine,
    required int cookingTimeMinutes,
    required int servings,
  }) {
    final ingredientsRu = ingredients
        .map((item) => _translateIngredientLine(item, 'ru'))
        .toList(growable: false);
    final ingredientsEn = ingredients
        .map((item) => _translateIngredientLine(item, 'en'))
        .toList(growable: false);
    return RecipeModel(
      id: id,
      title: title,
      titleRu: titleRu,
      titleEn: titleEn,
      description: description,
      descriptionRu: 'Сытное блюдо "$titleRu" из доступных продуктов.',
      descriptionEn: 'A satisfying $titleEn made from accessible ingredients.',
      ingredients: ingredients,
      ingredientsRu: ingredientsRu,
      ingredientsEn: ingredientsEn,
      steps: steps,
      stepsRu: _genericSteps(titleRu, 'ru'),
      stepsEn: _genericSteps(titleEn, 'en'),
      cookingTimeMinutes: cookingTimeMinutes,
      servings: servings,
      imageUrl: RecipeImageCatalog.imageForRecipe(
        id: id,
        title: title,
        titleRu: titleRu,
        titleEn: titleEn,
      ),
      language: 'kk',
      category: category,
      cuisine: cuisine,
      cuisineRu: _localizeCuisine(cuisine, 'ru'),
      cuisineEn: _localizeCuisine(cuisine, 'en'),
      difficulty: 'Easy',
      difficultyRu: 'Легко',
      difficultyEn: 'Easy',
      missingIngredients: ingredients,
      missingIngredientsRu: ingredientsRu,
      missingIngredientsEn: ingredientsEn,
      nutritionSummary: '$title үшін ұсынылған өнімдер',
      nutritionSummaryRu: 'Рекомендованные продукты для $titleRu',
      nutritionSummaryEn: 'Recommended products for $titleEn',
      createdAt: DateTime(2026, 1, 1),
    );
  }

  static List<String> _genericSteps(String title, String language) {
    switch (language) {
      case 'ru':
        return [
          'Подготовьте ингредиенты для "$title".',
          'Готовьте блюдо поэтапно на среднем огне.',
          'Подавайте горячим и украсьте по вкусу.',
        ];
      case 'en':
        return [
          'Prepare the ingredients for "$title".',
          'Cook the dish step by step over medium heat.',
          'Serve hot and garnish to taste.',
        ];
      default:
        return [
          '"$title" үшін ингредиенттерді дайындаңыз.',
          'Тағамды орташа отта кезең-кезеңімен пісіріңіз.',
          'Ыстық күйде ұсынып, талғамға сай әрлеңіз.',
        ];
    }
  }

  static String _localizeCuisine(String cuisine, String language) {
    const map = {
      'Kazakh': {'ru': 'Казахская', 'en': 'Kazakh'},
      'Home': {'ru': 'Домашняя', 'en': 'Homestyle'},
      'Slavic': {'ru': 'Славянская', 'en': 'Slavic'},
      'Italian': {'ru': 'Итальянская', 'en': 'Italian'},
      'Fresh': {'ru': 'Свежая', 'en': 'Fresh'},
      'Breakfast': {'ru': 'Завтрак', 'en': 'Breakfast'},
      'Salad': {'ru': 'Салаты', 'en': 'Salad'},
      'Central Asian': {'ru': 'Центральноазиатская', 'en': 'Central Asian'},
      'Asian': {'ru': 'Азиатская', 'en': 'Asian'},
      'Grill': {'ru': 'Гриль', 'en': 'Grill'},
      'Japanese': {'ru': 'Японская', 'en': 'Japanese'},
      'Mediterranean': {'ru': 'Средиземноморская', 'en': 'Mediterranean'},
      'American': {'ru': 'Американская', 'en': 'American'},
      'Middle Eastern': {'ru': 'Ближневосточная', 'en': 'Middle Eastern'},
      'Mexican': {'ru': 'Мексиканская', 'en': 'Mexican'},
    };
    return map[cuisine]?[language] ?? cuisine;
  }

  static String _translateIngredientLine(String value, String language) {
    final normalized = value.trim();
    final separators = [' - ', ' — ', ': '];
    for (final separator in separators) {
      if (normalized.contains(separator)) {
        final parts = normalized.split(separator);
        if (parts.length >= 2) {
          final head = _translateIngredientName(parts.first.trim(), language);
          return '$head$separator${parts.sublist(1).join(separator).trim()}';
        }
      }
    }
    return _translateIngredientName(normalized, language);
  }

  static String _translateIngredientName(String value, String language) {
    const map = {
      'ет': {'ru': 'Мясо', 'en': 'Meat'},
      'жылқы еті': {'ru': 'Конина', 'en': 'Horse meat'},
      'тауық еті': {'ru': 'Курица', 'en': 'Chicken'},
      'сиыр еті': {'ru': 'Говядина', 'en': 'Beef'},
      'пияз': {'ru': 'Лук', 'en': 'Onion'},
      'жуа': {'ru': 'Зеленый лук', 'en': 'Green onion'},
      'сарымсақ': {'ru': 'Чеснок', 'en': 'Garlic'},
      'картоп': {'ru': 'Картофель', 'en': 'Potato'},
      'сәбіз': {'ru': 'Морковь', 'en': 'Carrot'},
      'қызанақ': {'ru': 'Помидор', 'en': 'Tomato'},
      'қызылша': {'ru': 'Свекла', 'en': 'Beetroot'},
      'қырыққабат': {'ru': 'Капуста', 'en': 'Cabbage'},
      'күріш': {'ru': 'Рис', 'en': 'Rice'},
      'ұн': {'ru': 'Мука', 'en': 'Flour'},
      'қамыр': {'ru': 'Тесто', 'en': 'Dough'},
      'кеспе': {'ru': 'Лапша', 'en': 'Noodles'},
      'ірімшік': {'ru': 'Сыр', 'en': 'Cheese'},
      'кілегей': {'ru': 'Сливки', 'en': 'Cream'},
      'жеміс': {'ru': 'Фрукты', 'en': 'Fruit'},
      'жұмыртқа': {'ru': 'Яйцо', 'en': 'Egg'},
      'сүт': {'ru': 'Молоко', 'en': 'Milk'},
      'қара бұрыш': {'ru': 'Черный перец', 'en': 'Black pepper'},
      'бұрыш': {'ru': 'Перец', 'en': 'Pepper'},
      'қияр': {'ru': 'Огурец', 'en': 'Cucumber'},
      'макарон': {'ru': 'Макароны', 'en': 'Pasta'},
    };
    final translated = map[value.toLowerCase()]?[language];
    return translated ?? value;
  }
}
