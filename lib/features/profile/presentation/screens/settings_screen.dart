import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/providers/locale_provider.dart';
import 'package:sampatti_bazar/core/providers/theme_provider.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class AppSettingsScreen extends ConsumerStatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  ConsumerState<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends ConsumerState<AppSettingsScreen> {
  bool _enquiryUpdates = true;
  bool _savedSearchAlerts = true;
  bool _bookingUpdates = true;
  bool _offersPromos = false;
  bool _whatsappUpdates = true;
  bool? _maskPhoneOverride;

  Future<void> _setMaskPhone(bool value) async {
    final user = ref.read(currentUserDataProvider).value;
    if (user == null) return;
    setState(() => _maskPhoneOverride = value);
    try {
      await ref
          .read(userRepositoryProvider)
          .setMaskPhone(user.uid, user.phoneNumber, value);
      ref.invalidate(currentUserDataProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() => _maskPhoneOverride = !value);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update privacy setting')),
      );
    }
  }
  bool _showProfile = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = ref.watch(localeProvider);
    final user = ref.watch(currentUserDataProvider).value;
    final isEnglish = locale.languageCode == 'en';

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: 'Settings',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              children: [
                // Language pill selector matching Figma
                _sectionHeading(context, 'Language'),
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(28.w),
                    border: Border.all(
                      color: isDark
                          ? context.borderColor
                          : const Color(0xFFF0EAE4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (!isEnglish) {
                              ref.read(localeProvider.notifier).toggleLocale();
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            decoration: BoxDecoration(
                              color: isEnglish
                                  ? AppTheme.primaryOrange
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24.w),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'English',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: isEnglish
                                    ? Colors.white
                                    : context.primaryTextColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (isEnglish) {
                              ref.read(localeProvider.notifier).toggleLocale();
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            decoration: BoxDecoration(
                              color: !isEnglish
                                  ? AppTheme.primaryOrange
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24.w),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'हिंदी',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: !isEnglish
                                    ? Colors.white
                                    : context.primaryTextColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16.h),
                // Your Location Card
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(14.w),
                    border: Border.all(
                      color: isDark
                          ? context.borderColor
                          : const Color(0xFFF0EAE4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your location',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11.sp,
                          color: context.secondaryTextColor,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.mapPin,
                            size: 14.w,
                            color: AppTheme.primaryOrange,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            user?.location != null &&
                                    user!.location!.isNotEmpty
                                ? user.location!
                                : 'Indore, Madhya Pradesh',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w600,
                              color: context.primaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 18.h),
                // Notifications Card
                _sectionHeading(context, 'Notifications'),
                _cardGroup(context, isDark, [
                  _switchRow(
                    context,
                    'Enquiry & chat updates',
                    _enquiryUpdates,
                    (v) => setState(() => _enquiryUpdates = v),
                  ),
                  _switchRow(
                    context,
                    'Saved search alerts',
                    _savedSearchAlerts,
                    (v) => setState(() => _savedSearchAlerts = v),
                  ),
                  _switchRow(
                    context,
                    'Booking & order updates',
                    _bookingUpdates,
                    (v) => setState(() => _bookingUpdates = v),
                  ),
                  _switchRow(
                    context,
                    'Offers & promotions',
                    _offersPromos,
                    (v) => setState(() => _offersPromos = v),
                  ),
                  _switchRow(
                    context,
                    'WhatsApp updates',
                    _whatsappUpdates,
                    (v) => setState(() => _whatsappUpdates = v),
                    isLast: true,
                  ),
                ]),

                SizedBox(height: 18.h),
                // Privacy Card
                _sectionHeading(context, 'Privacy'),
                _cardGroup(context, isDark, [
                  _switchRow(
                    context,
                    'Mask my phone number',
                    _maskPhoneOverride ?? user?.maskPhone ?? true,
                    _setMaskPhone,
                  ),
                  _switchRow(
                    context,
                    'Show my profile to sellers',
                    _showProfile,
                    (v) => setState(() => _showProfile = v),
                  ),
                  _switchRow(
                    context,
                    'Dark Mode',
                    isDark,
                    (_) => ref.read(themeProvider.notifier).toggleTheme(),
                    isLast: true,
                  ),
                ]),

                SizedBox(height: 16.h),
                _linkRow(
                  context,
                  isDark,
                  LucideIcons.fileText,
                  'Terms Of Use',
                  () => _showInfoDialog(
                    context,
                    'Terms Of Use',
                    'Sampatti Bazar connects verified property buyers, sellers, and service providers directly with zero brokerage.',
                  ),
                ),
                _linkRow(
                  context,
                  isDark,
                  LucideIcons.shield,
                  'Privacy Policy',
                  () => _showInfoDialog(
                    context,
                    'Privacy Policy',
                    'Your phone number and documents are protected and only shared with your explicit consent.',
                  ),
                ),
                _linkRow(
                  context,
                  isDark,
                  LucideIcons.building2,
                  'Switch to Seller Mode',
                  () => context.push('/add-property'),
                ),
              ],
            ),
          ),

          // Exact Figma Sticky Bottom Bar: Logout (Red Outline) | Delete Account (Solid Orange)
          Container(
            padding: EdgeInsets.fromLTRB(
              16.w,
              10.h,
              16.w,
              MediaQuery.of(context).padding.bottom + 12.h,
            ),
            decoration: BoxDecoration(
              color: context.cardColor,
              border: Border(top: BorderSide(color: context.borderColor)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46.h,
                    child: OutlinedButton(
                      onPressed: () {
                        showFigmaConfirmDialog(
                          context,
                          icon: LucideIcons.logOut,
                          title: 'Logout',
                          subtitle: 'Are you sure you want to logout?',
                          confirmText: 'Confirm',
                          onConfirm: () async {
                            await ref
                                .read(userRepositoryProvider)
                                .clearCache();
                            await ref.read(authRepositoryProvider).signOut();
                            if (context.mounted) context.go('/login');
                          },
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFEF4444)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.w),
                        ),
                      ),
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: SizedBox(
                    height: 46.h,
                    child: ElevatedButton(
                      onPressed: () {
                        showFigmaConfirmDialog(
                          context,
                          icon: LucideIcons.trash2,
                          title: 'Delete Account',
                          subtitle:
                              'This action is permanent and cannot be undone.',
                          confirmText: 'Delete',
                          onConfirm: () async {
                            try {
                              await ref
                                  .read(userRepositoryProvider)
                                  .clearCache();
                              await ref
                                  .read(authRepositoryProvider)
                                  .deleteAccount();
                              if (context.mounted) context.go('/login');
                            } on FirebaseAuthException catch (e) {
                              if (!context.mounted) return;
                              final msg = e.code == 'requires-recent-login'
                                  ? 'Please log out and sign in again before deleting your account.'
                                  : (e.message ?? 'Could not delete account');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            }
                          },
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.w),
                        ),
                      ),
                      child: Text(
                        'Delete Account',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14.5.sp,
          fontWeight: FontWeight.w700,
          color: context.primaryTextColor,
        ),
      ),
    );
  }

  Widget _cardGroup(BuildContext context, bool isDark, List<Widget> children) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(14.w),
        border: Border.all(
          color: isDark ? context.borderColor : const Color(0xFFF0EAE4),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _switchRow(
    BuildContext context,
    String title,
    bool value,
    ValueChanged<bool> onChanged, {
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: context.primaryTextColor,
                  ),
                ),
              ),
              Switch(
                value: value,
                activeThumbColor: Colors.white,
                activeTrackColor: AppTheme.primaryOrange,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
        if (!isLast) Divider(height: 1, color: context.borderColor),
      ],
    );
  }

  Widget _linkRow(
    BuildContext context,
    bool isDark,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(14.w),
          border: Border.all(
            color: isDark ? context.borderColor : const Color(0xFFF0EAE4),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xFFF4F2F0),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16.w, color: context.primaryTextColor),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: context.primaryTextColor,
                ),
              ),
            ),
            const FigmaChevronCircle(),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          body,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
