import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/session_controller.dart';
import '../utils/app_theme.dart';
import '../widgets/common/glass_card.dart';
import 'payment_screen.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final isPremium = session.user?.isPremium == true;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Upgrade to Premium',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Get unlimited recipes, unlimited AI scans, a premium badge, and no daily restrictions.',
                  style: TextStyle(color: Colors.white70, height: 1.45),
                ),
                const SizedBox(height: 24),
                const GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PremiumFeature('Unlimited recipe views'),
                      _PremiumFeature('Unlimited AI ingredient scans'),
                      _PremiumFeature('Premium badge in profile'),
                      _PremiumFeature('No locked recipe cards'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppTheme.goldAccent.withValues(alpha: 0.28),
                    ),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        '\$3/month',
                        style: TextStyle(
                          color: AppTheme.goldAccent,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'One simple premium plan for the full app experience.',
                        style: TextStyle(color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (isPremium)
                  const GlassCard(
                    child: Text(
                      'Premium is already active on this account.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PaymentScreen()),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.goldAccent,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Upgrade Now'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showPremiumLimitDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Upgrade to Premium'),
      content: const Text(
        'You reached your free limit.\nUnlock unlimited recipes and AI ingredient scans.\n\n\$3/month',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Maybe Later'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PremiumScreen()),
            );
          },
          child: const Text('Upgrade Now'),
        ),
      ],
    ),
  );
}

class _PremiumFeature extends StatelessWidget {
  const _PremiumFeature(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppTheme.goldAccent),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
