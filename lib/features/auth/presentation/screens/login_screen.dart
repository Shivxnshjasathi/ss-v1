import 'package:sampatti_bazar/core/router/auth_guard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/core/utils/routing_utils.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isEmailLogin = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onGetOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit mobile number'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    await ref.read(authRepositoryProvider).verifyPhoneNumber(
          phoneNumber: '+91$phone',
          verificationCompleted: (credential) async {
            if (!mounted) return;
            await ref
                .read(authRepositoryProvider)
                .signInWithCredential(credential);
            if (!mounted) return;
            setState(() => _isLoading = false);
            final user = ref.read(authRepositoryProvider).currentUser;
            if (user != null) {
              final profile =
                  await ref.read(userRepositoryProvider).getUser(user.uid);
              if (!mounted) return;
              if (profile == null) {
                context.go('/onboarding');
              } else {
                RoutingUtils.navigateByRole(context, profile);
              }
            }
          },
          verificationFailed: (e) {
            if (!mounted) return;
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Verification failed: ${e.message}')),
            );
          },
          codeSent: (verificationId) {
            if (!mounted) return;
            setState(() => _isLoading = false);
            context.push(
              '/otp',
              extra: {
                'phoneNumber': phone,
                'verificationId': verificationId,
              },
            );
          },
          codeAutoRetrievalTimeout: (_) {},
        );
  }

  void _onEmailLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid email and 6+ character password'),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final authRepo = ref.read(authRepositoryProvider);
      try {
        await authRepo.signInWithEmailAndPassword(email, password);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found' ||
            e.code == 'invalid-credential' ||
            e.code == 'invalid-email') {
          try {
            await authRepo.createUserWithEmailAndPassword(email, password);
          } on FirebaseAuthException catch (regErr) {
            if (regErr.code == 'email-already-in-use') {
              throw Exception('Incorrect password for this email.');
            } else {
              throw Exception(regErr.message ?? 'Registration failed.');
            }
          }
        } else {
          rethrow;
        }
      }
      if (!mounted) return;
      if (ref.read(authRepositoryProvider).needsEmailVerification) {
        context.go(verifyEmailRoute);
        return;
      }
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user != null) {
        final profile = await ref.read(userRepositoryProvider).getUser(user.uid);
        if (!mounted) return;
        if (profile == null) {
          context.go('/onboarding');
        } else {
          RoutingUtils.navigateByRole(context, profile);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter your email address above to reset password'),
        ),
      );
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset link sent to your email'),
          backgroundColor: AppTheme.verifiedGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send reset email: $e')),
      );
    }
  }

  void _onGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final cred = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (!mounted) return;
      if (cred != null && cred.user != null) {
        final profile =
            await ref.read(userRepositoryProvider).getUser(cred.user!.uid);
        if (!mounted) return;
        if (profile == null) {
          context.go('/onboarding');
        } else {
          RoutingUtils.navigateByRole(context, profile);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google sign-in failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 18.h),
              Text(
                'Welcome To\nSampattibazar',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 30.sp,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navyDark,
                  height: 1.25,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                _isEmailLogin
                    ? 'Sign in or create an account with your email'
                    : 'Login or sign up with your mobile number',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.sp,
                  color: AppTheme.textSecondary,
                ),
              ),
              SizedBox(height: 28.h),

              if (!_isEmailLogin) ...[
                Text(
                  'Mobile number',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.navyDark,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.w),
                    border: Border.all(
                      color: const Color(0xFFEAE4DE),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 14.w),
                      Icon(
                        LucideIcons.phoneCall,
                        size: 16.w,
                        color: AppTheme.textSecondary,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        '+91',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.navyDark,
                            letterSpacing: 0.5,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: '***** *****',
                            hintStyle: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.5.sp,
                              color: AppTheme.textSecondary
                                  .withValues(alpha: 0.55),
                              letterSpacing: 1.0,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 2.h),
                      width: 18.w,
                      height: 18.w,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOrange,
                        borderRadius: BorderRadius.circular(4.w),
                      ),
                      child: Icon(
                        Icons.check,
                        size: 13.w,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11.5.sp,
                            color: AppTheme.navyDark,
                            height: 1.5,
                          ),
                          children: const [
                            TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms of Use',
                              style: TextStyle(
                                color: AppTheme.primaryOrange,
                                decoration: TextDecoration.underline,
                                decorationColor: AppTheme.primaryOrange,
                              ),
                            ),
                            TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: AppTheme.primaryOrange,
                                decoration: TextDecoration.underline,
                                decorationColor: AppTheme.primaryOrange,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ', and consent to receive OTP & updates on WhatsApp/SMS.',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onGetOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.w),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Get OTP',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                  ),
                ),
              ] else ...[
                Text(
                  'Email Address',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.navyDark,
                  ),
                ),
                SizedBox(height: 8.h),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'you@example.com',
                    prefixIcon: Icon(LucideIcons.mail, size: 18),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Password',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.navyDark,
                  ),
                ),
                SizedBox(height: 8.h),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: 'Enter password',
                    prefixIcon: Icon(LucideIcons.lock, size: 18),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isLoading ? null : _onForgotPassword,
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onEmailLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.w),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Sign In'),
                  ),
                ),
              ],

              SizedBox(height: 18.h),
              Row(
                children: [
                  const Expanded(child: Divider(color: Color(0xFFECE6E0))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: Text(
                      'or',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5.sp,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider(color: Color(0xFFECE6E0))),
                ],
              ),
              SizedBox(height: 18.h),

              SizedBox(
                width: double.infinity,
                height: 46.h,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : _onGoogleSignIn,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.navyDark,
                    side: const BorderSide(color: Color(0xFFEAE4DE)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26.w),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        FigmaAssets.icGoogle,
                        width: 18.w,
                        height: 18.w,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        'Continue with Google',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.navyDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Center(
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => setState(() => _isEmailLogin = !_isEmailLogin),
                  child: Text(
                    _isEmailLogin
                        ? 'Continue with Mobile OTP'
                        : 'Sign in with Email',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
