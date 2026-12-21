import 'package:sampatti_bazar/core/router/auth_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/core/utils/routing_utils.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Rules reject unverified password accounts, so skip the profile read.
    if (ref.read(authRepositoryProvider).needsEmailVerification) {
      if (mounted) context.go(verifyEmailRoute);
      return;
    }

    final cachedUser = await ref.read(userRepositoryProvider).getCachedUser();

    if (cachedUser != null) {
      if (!mounted) return;
      RoutingUtils.navigateByRole(context, cachedUser);
      return;
    }

    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      context.go('/welcome');
    } else {
      try {
        final profile = await ref.read(userRepositoryProvider).getUser(user.uid);
        if (!mounted) return;
        if (profile == null) {
          context.go('/onboarding');
        } else {
          RoutingUtils.navigateByRole(context, profile);
        }
      } catch (e) {
        if (!mounted) return;
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Image.asset(
                FigmaAssets.splashLogo,
                width: 224.w,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 36.h,
              child: Center(
                child: SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: const CircularProgressIndicator(
                    color: AppTheme.primaryOrange,
                    strokeWidth: 2.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
