import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'controllers/scan_controller.dart';
import 'controllers/session_controller.dart';
import 'providers/payment_provider.dart';
import 'providers/recipe_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/dastarkhan_repository.dart';
import 'screens/splash_screen.dart';
import 'services/ai_recognition_service.dart';
import 'services/app_runtime.dart';
import 'services/auth_service.dart';
import 'services/claude_service.dart';
import 'services/payment_service.dart';
import 'services/recipe_catalog_service.dart';
import 'services/recipe_service.dart';
import 'services/sound_service.dart';
import 'services/storage_service.dart';
import 'utils/app_localizations.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await AppRuntime.initialize();
  runApp(const DastarkhanApp());
}

class DastarkhanApp extends StatelessWidget {
  const DastarkhanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<RecipeService>(create: (_) => RecipeService()),
        Provider<ClaudeAIService>(create: (_) => ClaudeAIService()),
        Provider<StorageService>(create: (_) => StorageService()),
        Provider<RecipeCatalogService>(
            create: (_) => const RecipeCatalogService()),
        Provider<AIRecognitionService>(create: (_) => AIRecognitionService()),
        Provider<PaymentService>(create: (_) => const PaymentService()),
        ProxyProvider<AuthService, AuthRepository>(
          update: (_, authService, __) => AuthRepository(authService),
        ),
        ProxyProvider4<RecipeService, ClaudeAIService, AIRecognitionService,
            StorageService,
            DastarkhanRepository>(
          update: (_, recipeService, claudeService, recognitionService,
                  storageService, __) =>
              DastarkhanRepository(
            recipeService,
            claudeService,
            recognitionService,
            storageService,
          ),
        ),
        ChangeNotifierProvider<SessionController>(
          create: (context) => SessionController(
            context.read<AuthRepository>(),
            context.read<DastarkhanRepository>(),
          ),
        ),
        ChangeNotifierProvider<RecipeProvider>(
          create: (context) => RecipeProvider(
            context.read<RecipeCatalogService>(),
          ),
        ),
        ChangeNotifierProvider<PaymentProvider>(
          create: (context) => PaymentProvider(
            context.read<PaymentService>(),
          ),
        ),
        ChangeNotifierProxyProvider2<DastarkhanRepository, AuthRepository,
            ScanController>(
          create: (context) => ScanController(
            context.read<DastarkhanRepository>(),
            context.read<AuthRepository>(),
          ),
          update: (_, repository, authRepository, previous) =>
              previous ??
              ScanController(
                repository,
                authRepository,
              ),
        ),
      ],
      child: Consumer<SessionController>(
        builder: (context, session, _) {
          SoundService.instance.setEnabled(session.soundEnabled);
          return MaterialApp(
            title: 'Dastarkhan AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: session.themeMode,
            locale: session.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
