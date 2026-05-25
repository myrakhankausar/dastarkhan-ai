import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/session_controller.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final textPrimary = AppTheme.themedTextPrimary(context);
    final textSecondary = AppTheme.themedTextSecondary(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('language'),
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.t('language_instant'),
                  style: TextStyle(color: textSecondary),
                ),
                const SizedBox(height: 14),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'kk', label: Text('Қазақша')),
                    ButtonSegment(value: 'ru', label: Text('Русский')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {session.preferredLanguage},
                  onSelectionChanged: (selection) {
                    context.read<SessionController>().setPreferredLanguage(
                          selection.first,
                        );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('appearance'),
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.t('theme_mode_subtitle'),
                  style: TextStyle(color: textSecondary),
                ),
                const SizedBox(height: 14),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(context.t('theme_light')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(context.t('theme_dark')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(context.t('theme_system')),
                    ),
                  ],
                  selected: {session.themeMode},
                  onSelectionChanged: (selection) {
                    context.read<SessionController>().setThemeMode(
                          selection.first,
                        );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: session.soundEnabled,
              activeThumbColor: AppTheme.goldAccent,
              activeTrackColor: AppTheme.goldAccent.withValues(alpha: 0.35),
              title: Text(
                context.t('sound'),
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                context.t('sound_subtitle'),
                style: TextStyle(color: textSecondary),
              ),
              onChanged: (value) {
                context.read<SessionController>().setSoundEnabled(value);
              },
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('notifications'),
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.t('notification_hint'),
                  style: TextStyle(color: textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
