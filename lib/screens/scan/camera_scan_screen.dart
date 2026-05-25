import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../controllers/scan_controller.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/glass_card.dart';
import 'ai_loading_screen.dart';

class CameraScanScreen extends StatelessWidget {
  const CameraScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scan = context.watch<ScanController>();
    return Scaffold(
      appBar: AppBar(title: Text('📸 ${context.t('scan_camera_title')}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t('scan_camera_intro_title'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppTheme.themedTextPrimary(context),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.t('scan_camera_intro_subtitle'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.themedTextSecondary(context),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GlassCard(
                  radius: 28,
                  child: scan.selectedBytes == null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.photo_camera_back_outlined,
                                size: 72,
                                color: AppTheme.goldAccent,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                context.t('scan_no_photo'),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color:
                                          AppTheme.themedTextPrimary(context),
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.memory(
                            scan.selectedBytes!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pick(context, ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(context.t('gallery')),
                    ),
                  ),
                  if (!kIsWeb) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pick(context, ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(context.t('camera')),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: scan.selectedBytes == null
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AiLoadingScreen(),
                          ),
                        );
                      },
                icon: const Icon(Icons.auto_awesome),
                label: Text(context.t('start_ai_analysis')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked == null || !context.mounted) return;
    await context.read<ScanController>().setImage(picked);
  }
}
