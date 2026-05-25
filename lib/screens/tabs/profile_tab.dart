import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/session_controller.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/glass_card.dart';
import '../auth/login_screen.dart';
import '../premium_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../scan_history_screen.dart';
import '../settings/settings_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final user = session.user;

    if (user == null) {
      return Scaffold(
        body: Center(
          child: Text(
            context.t('profile_login_required'),
            style: TextStyle(color: AppTheme.themedTextSecondary(context)),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.t('profile'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            GlassCard(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: AppTheme.softGreen,
                    backgroundImage:
                        user.avatar != null ? NetworkImage(user.avatar!) : null,
                    child: user.avatar == null
                        ? Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : 'D',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.themedTextPrimary(context),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user.email,
                    style: TextStyle(
                      color: AppTheme.themedTextPrimary(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: user.isPremium
                          ? AppTheme.goldAccent.withValues(alpha: 0.18)
                          : AppTheme.softGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      user.isPremium ? 'Premium member' : 'Free plan',
                      style: TextStyle(
                        color: user.isPremium
                            ? AppTheme.goldAccent
                            : AppTheme.themedTextPrimary(context),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  _MetricRow(
                    label: 'Recipes viewed today',
                    value: '${user.dailyRecipesUsed} / ${user.dailyLimit}',
                  ),
                  const SizedBox(height: 12),
                  _MetricRow(
                    label: 'Ingredient scans today',
                    value: user.isPremium
                        ? 'Unlimited'
                        : '${user.dailyScansUsed} / ${user.dailyScanLimit}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  _ProfileAction(
                    icon: Icons.edit_outlined,
                    title: context.t('edit_profile'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    ),
                  ),
                  _ProfileAction(
                    icon: Icons.history_rounded,
                    title: context.t('scan_history'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScanHistoryScreen(),
                      ),
                    ),
                  ),
                  _ProfileAction(
                    icon: Icons.workspace_premium_outlined,
                    title: context.t('premium_subscription'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PremiumScreen()),
                    ),
                  ),
                  _ProfileAction(
                    icon: Icons.settings_outlined,
                    title: context.t('settings'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: session.isLoading
                  ? null
                  : () async {
                      await context.read<SessionController>().signOut();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
              icon: const Icon(Icons.logout_rounded),
              label: Text(context.t('logout')),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: AppTheme.themedTextSecondary(context)),
        ),
        Text(
          value,
          style: TextStyle(
            color: AppTheme.themedTextPrimary(context),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppTheme.goldAccent),
      title: Text(
        title,
        style: TextStyle(color: AppTheme.themedTextPrimary(context)),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
      onTap: onTap,
    );
  }
}
