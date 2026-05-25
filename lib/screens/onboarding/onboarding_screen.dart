import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/session_controller.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/glass_card.dart';
import '../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _finish,
                    child: Text(context.t('skip')),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (value) => setState(() => _index = value),
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return Center(
                        child: GlassCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(page.emoji,
                                  style: const TextStyle(fontSize: 84)),
                              const SizedBox(height: 28),
                              Text(
                                page.title(context),
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color:
                                          AppTheme.themedTextPrimary(context),
                                    ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                page.description(context),
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color:
                                          AppTheme.themedTextSecondary(context),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: _index == i ? 28 : 8,
                      decoration: BoxDecoration(
                        color: _index == i
                            ? AppTheme.goldAccent
                            : AppTheme.themedMutedText(context)
                                .withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _index == _pages.length - 1 ? _finish : _next,
                  child: Text(_index == _pages.length - 1
                      ? context.t('start')
                      : context.t('next_step')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _next() async {
    await _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _finish() async {
    await context.read<SessionController>().completeOnboarding();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  List<_OnboardingPageData> get _pages => [
        const _OnboardingPageData(
          emoji: '📸',
          titleKey: 'onboarding_scan_title',
          descriptionKey: 'onboarding_scan_description',
        ),
        const _OnboardingPageData(
          emoji: '🤖',
          titleKey: 'onboarding_ai_title',
          descriptionKey: 'onboarding_ai_description',
        ),
        const _OnboardingPageData(
          emoji: '🍽️',
          titleKey: 'onboarding_result_title',
          descriptionKey: 'onboarding_result_description',
        ),
      ];
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.emoji,
    required this.titleKey,
    required this.descriptionKey,
  });

  final String emoji;
  final String titleKey;
  final String descriptionKey;

  String title(BuildContext context) => context.t(titleKey);
  String description(BuildContext context) => context.t(descriptionKey);
}
