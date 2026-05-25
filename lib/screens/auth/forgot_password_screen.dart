import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/session_controller.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Құпия сөзді қалпына келтіру')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Email адресіңізді енгізіңіз. Біз сізге құпия сөзді қалпына келтіру сілтемесін жібереміз.',
                  style: TextStyle(color: AppTheme.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email енгізіңіз';
                    }
                    if (!value.contains('@')) {
                      return 'Email форматы қате';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: session.isLoading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          final messenger = ScaffoldMessenger.of(context);
                          final controller = context.read<SessionController>();
                          await controller.sendPasswordReset(
                            _emailController.text,
                          );
                          if (!mounted) return;
                          setState(() => _sent = controller.error == null);
                          if (controller.error != null) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(controller.error!)),
                            );
                          }
                        },
                  child: Text(
                    _sent ? context.t('resend') : context.t('send_link'),
                  ),
                ),
                if (_sent) ...[
                  const SizedBox(height: 18),
                  Text(
                    context.t('password_reset_sent'),
                    style: const TextStyle(color: AppTheme.goldAccent),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
