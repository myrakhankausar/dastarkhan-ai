import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class StripeService {
  static const _monthlyCheckoutUrl = String.fromEnvironment(
    'STRIPE_MONTHLY_PAYMENT_LINK',
  );
  static const _yearlyCheckoutUrl = String.fromEnvironment(
    'STRIPE_YEARLY_PAYMENT_LINK',
  );

  Future<bool> startCheckout({
    required BuildContext context,
    required String plan,
  }) async {
    final url = _checkoutUrlFor(plan);
    if (url != null && url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }

    if (!context.mounted) return false;
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Төлем аяқталды ма?'),
              content: Text(
                url == null || url.isEmpty
                    ? 'Stripe checkout сілтемесі бапталмаған. Demo режимде Premium белсендіруді растаңыз.'
                    : 'Stripe төлемін сәтті аяқтасаңыз, Premium белсендіруді растаңыз.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Әлі емес'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Иә, төледім'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  String? _checkoutUrlFor(String plan) {
    switch (plan) {
      case 'yearly':
        return _yearlyCheckoutUrl;
      case 'monthly':
      default:
        return _monthlyCheckoutUrl;
    }
  }
}
