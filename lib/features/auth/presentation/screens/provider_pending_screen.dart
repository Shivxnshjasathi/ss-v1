import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/routing_utils.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/shared/widgets/primary_button.dart';

/// Shown to provider roles until an admin approves the account.
class ProviderPendingScreen extends ConsumerStatefulWidget {
  const ProviderPendingScreen({super.key});

  @override
  ConsumerState<ProviderPendingScreen> createState() =>
      _ProviderPendingScreenState();
}

class _ProviderPendingScreenState extends ConsumerState<ProviderPendingScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // The cached profile may predate the approval.
    WidgetsBinding.instance.addPostFrameCallback((_) => _check(silent: true));
  }

  Future<void> _check({bool silent = false}) async {
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final profile = await ref.read(userRepositoryProvider).getUser(uid);
      if (!mounted) return;
      if (profile != null && profile.providerApproved) {
        RoutingUtils.navigateByRole(context, profile);
      } else if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your account is still under review.')),
        );
      }
    } catch (_) {
      if (mounted && !silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not check right now.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  Icons.hourglass_top_rounded,
                  size: 40,
                  color: AppTheme.primaryOrange,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Approval pending',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.navyDark,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Our team is reviewing your partner account. You can browse properties and services in the meantime.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: 'Continue to app',
                onPressed: () => context.go('/home'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy ? null : _check,
                child: const Text('Check approval status'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
