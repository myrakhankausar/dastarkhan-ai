import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/session_controller.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../home_screen.dart';
import 'login_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Center(
                child: Text('📩', style: TextStyle(fontSize: 84)),
              ),
              const SizedBox(height: 20),
              Text(
                context.t('email_verification_wait'),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                context.t(
                  'email_verification_sent',
                  params: {'email': session.user?.email ?? ''},
                ),
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: session.isLoading ? null : _refresh,
                child: Text(context.t('check')),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: session.isLoading
                    ? null
                    : () => context
                        .read<SessionController>()
                        .sendVerificationEmail(),
                child: Text(context.t('resend_verification')),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () async {
                  await context.read<SessionController>().signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                child: Text(context.t('sign_in_another')),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    final session = context.read<SessionController>();
    final verified = await session.reloadVerification();
    if (!mounted || !verified) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }
}
