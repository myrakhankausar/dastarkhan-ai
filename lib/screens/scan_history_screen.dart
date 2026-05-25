import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/session_controller.dart';
import '../models/scan_history_model.dart';
import '../repositories/dastarkhan_repository.dart';
import '../utils/app_localizations.dart';
import '../utils/app_theme.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/glass_card.dart';

class ScanHistoryScreen extends StatelessWidget {
  const ScanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<SessionController>().user?.uid;
    final repository = context.read<DastarkhanRepository>();

    return Scaffold(
      appBar: AppBar(title: Text('📚 ${context.t('scan_history')}')),
      body: uid == null
          ? EmptyState(
              icon: '📚',
              title: context.t('scan_history'),
              description: context.t('login_required'),
            )
          : StreamBuilder<List<ScanHistoryModel>>(
              stream: repository.watchScanHistory(uid),
              builder: (context, snapshot) {
                final items = snapshot.data ?? const <ScanHistoryModel>[];
                if (items.isEmpty) {
                  return EmptyState(
                    icon: '🕵️',
                    title: context.t('scan_history_empty_title'),
                    description: context.t('scan_history_empty_subtitle'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return GlassCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.goldAccent.withValues(alpha: 0.18),
                          child: const Icon(Icons.auto_awesome),
                        ),
                        title: Text(
                          item.ingredients.join(', '),
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${item.language.toUpperCase()} • ${item.createdAt.toLocal().toString().substring(0, 16)}',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: items.length,
                );
              },
            ),
    );
  }
}
