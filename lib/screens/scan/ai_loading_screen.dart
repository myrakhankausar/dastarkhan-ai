import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/scan_controller.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/glass_card.dart';
import '../premium_screen.dart';
import 'ingredient_result_screen.dart';

class AiLoadingScreen extends StatefulWidget {
  const AiLoadingScreen({super.key});

  @override
  State<AiLoadingScreen> createState() => _AiLoadingScreenState();
}

class _AiLoadingScreenState extends State<AiLoadingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: const SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: GlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: CircularProgressIndicator(
                        color: AppTheme.goldAccent,
                        strokeWidth: 4,
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Analyzing your ingredients...',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'We are sending your photo to the vision model and waiting for structured ingredient JSON.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _start() async {
    final controller = context.read<ScanController>();
    final success = await controller.analyzeCurrentImage();
    if (!mounted) return;

    if (controller.needsPremium) {
      await showPremiumLimitDialog(context);
      if (mounted) {
        Navigator.pop(context);
      }
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const IngredientResultScreen()),
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.error ?? 'Couldn\'t recognize food. Try brighter photo.',
          ),
        ),
      );
    }
  }
}
