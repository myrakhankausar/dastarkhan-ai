import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/session_controller.dart';
import '../../utils/app_localizations.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  String _language = 'kk';

  @override
  void initState() {
    super.initState();
    final user = context.read<SessionController>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _language = user?.preferredLanguage ?? 'kk';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    return Scaffold(
      appBar: AppBar(title: Text(context.t('edit_profile'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Аты-жөніңіз',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'kk', label: Text('Қазақша')),
                  ButtonSegment(value: 'ru', label: Text('Русский')),
                ],
                selected: {_language},
                onSelectionChanged: (selection) {
                  setState(() => _language = selection.first);
                },
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: session.isLoading
                    ? null
                    : () async {
                        await context.read<SessionController>().updateProfile(
                              name: _nameController.text.trim(),
                              preferredLanguage: _language,
                              avatar: session.user?.avatar,
                            );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                      },
                child: Text(context.t('save')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
