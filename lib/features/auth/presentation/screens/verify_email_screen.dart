import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/shared/widgets/primary_button.dart';

/// Holds password accounts until their email address is verified.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _busy = false;

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _check() async {
    setState(() => _busy = true);
    try {
      final verified =
          await ref.read(authRepositoryProvider).refreshEmailVerified();
      if (!mounted) return;
      if (verified) {
        context.go('/');
      } else {
        _show('Not verified yet. Open the link in the email we sent you.');
      }
    } catch (_) {
      _show('Could not check right now. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    await ref.read(authRepositoryProvider).sendEmailVerification();
    _show('Verification email sent.');
  }

  Future<void> _signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(authRepositoryProvider).currentUser?.email ?? '';
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: AppTheme.softPeach,
                child: Icon(
                  Icons.mark_email_unread_outlined,
                  size: 40,
                  color: AppTheme.primaryOrange,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Verify your email',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.navyDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'We sent a verification link to $email. Open it, then come back and continue.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: "I've verified",
                isLoading: _busy,
                onPressed: _check,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _resend,
                child: const Text('Resend email'),
              ),
              TextButton(
                onPressed: _signOut,
                child: const Text('Use a different account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
