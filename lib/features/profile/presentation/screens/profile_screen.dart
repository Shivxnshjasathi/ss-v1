import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final userAsync = ref.watch(currentUserDataProvider);
    final user = userAsync.value;
    final myListingsCount = user != null
        ? (ref.watch(propertiesByOwnerProvider(user.uid)).value?.length ?? 0)
        : 0;
    final savedAsync = user != null
        ? ref.watch(savedPropertiesProvider(user.uid))
        : const AsyncValue.data([]);
    final savedCount = savedAsync.value?.length ?? 0;

    final displayName = (user?.name != null && user!.name!.isNotEmpty)
        ? user.name!
        : 'Sampatti Member';
    final phoneText = (user?.phoneNumber != null &&
            user!.phoneNumber.isNotEmpty)
        ? user.phoneNumber
        : '+91 98765 43210';
    final emailText = (user != null && user.email.isNotEmpty)
        ? user.email
        : 'member@sampattibazar.in';

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: CustomScrollView(
        slivers: [
          // Exact Figma My Profile Wave Header with Overlapping Avatar
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(24.w)),
                  child: Container(
                    width: double.infinity,
                    height: 152.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [AppTheme.cardDark, AppTheme.surfaceDark]
                            : [
                                const Color(0xFFFFFAF7),
                                const Color(0xFFFFEEE2),
                              ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        if (!isDark)
                          Positioned.fill(
                            child: Image.asset(
                              FigmaAssets.headerWaveProfile,
                              fit: BoxFit.cover,
                            ),
                          ),
                        SafeArea(
                          bottom: false,
                          child: Padding(
                            padding:
                                EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'My Profile',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 21.sp,
                                    fontWeight: FontWeight.w700,
                                    color: context.primaryTextColor,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => context.push('/profile/edit'),
                                  child: Container(
                                    width: 42.w,
                                    height: 42.w,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primaryOrange,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      LucideIcons.pencil,
                                      color: Colors.white,
                                      size: 18.w,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Overlapping Avatar with Orange Border + Camera Badge
                Positioned(
                  top: 114.h,
                  child: GestureDetector(
                    onTap: () => context.push('/profile/edit'),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 72.w,
                          height: 72.w,
                          padding: EdgeInsets.all(2.w),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryOrange,
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              FigmaAssets.avatarDefault,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          right: -2.w,
                          bottom: 0,
                          child: Container(
                            width: 24.w,
                            height: 24.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Icon(
                              LucideIcons.camera,
                              size: 13.w,
                              color: const Color(0xFF0EA5E9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Identity + Stats + Sections
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 44.h, 16.w, 28.h),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Centered Identity matching Figma
                Center(
                  child: Column(
                    children: [
                      Text(
                        displayName,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w700,
                          color: context.primaryTextColor,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.phoneCall,
                            size: 13.w,
                            color: context.secondaryTextColor,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            phoneText,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.sp,
                              color: context.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.mail,
                            size: 13.w,
                            color: context.secondaryTextColor,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            emailText,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.sp,
                              color: context.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.verifiedGreenBg,
                          borderRadius: BorderRadius.circular(20.w),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.shieldCheck,
                              size: 12.w,
                              color: AppTheme.verifiedGreen,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Verified User',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10.5.sp,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.verifiedGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                // 3 Stat Cards: Listings | Enquiries | Saved
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        count: '$myListingsCount',
                        label: 'Listings',
                        onTap: () => context.push('/properties/my'),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _StatCard(
                        count: '0',
                        label: 'Enquiries',
                        onTap: () => context.push('/chats'),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _StatCard(
                        count: '$savedCount',
                        label: 'Saved',
                        onTap: () => context.push('/saved'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 22.h),

                // PROPERTIES Section
                _SectionLabel('PROPERTIES'),
                _ProfileMenuItem(
                  icon: LucideIcons.house,
                  title: 'My Properties',
                  subtitle: 'Manage & post listings',
                  onTap: () => context.push('/properties/my'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.messageSquare,
                  title: 'My Enquiries',
                  subtitle: 'Active chats with owners',
                  onTap: () => context.push('/chats'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.heart,
                  title: 'Saved Properties',
                  subtitle: '$savedCount Saved',
                  onTap: () => context.push('/saved'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.clock,
                  title: 'Recent Searches',
                  onTap: () => context.go('/explore'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.tag,
                  title: 'My Offers',
                  subtitle: 'Track property offers',
                  onTap: () => context.push('/notifications'),
                ),

                SizedBox(height: 16.h),
                // BOOKINGS & ORDERS Section
                _SectionLabel('BOOKINGS & ORDERS'),
                _ProfileMenuItem(
                  icon: LucideIcons.calendarCheck,
                  title: 'Site Visits',
                  subtitle: 'Upcoming scheduled visits',
                  onTap: () => context.push('/services/tracking'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.package,
                  title: 'Material Orders',
                  subtitle: 'Track construction deliveries',
                  onTap: () => context.push('/services/marketplace'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.scale,
                  title: 'Legal & Valuation Cases',
                  subtitle: 'Documents & reports',
                  onTap: () => context.push('/services/legal'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.landmark,
                  title: 'Home Loan Application',
                  subtitle: 'Check eligibility & status',
                  onTap: () => context.push('/services/loan'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.compass,
                  title: 'Architect',
                  onTap: () => context
                      .push('/services/construction?service=Architecture'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.truck,
                  title: 'Movers',
                  onTap: () => context.push('/services/movers'),
                ),

                SizedBox(height: 16.h),
                // ACCOUNT Section
                _SectionLabel('ACCOUNT'),
                _ProfileMenuItem(
                  icon: LucideIcons.lifeBuoy,
                  title: 'Help & Support',
                  onTap: () => context.push('/profile/support'),
                ),
                _ProfileMenuItem(
                  icon: LucideIcons.settings,
                  title: 'Settings',
                  subtitle: 'Language, notifications, privacy',
                  onTap: () => context.push('/profile/settings'),
                ),
                SizedBox(height: 12.h),

                // Logout button preserving cache clear + signOut
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showFigmaConfirmDialog(
                        context,
                        icon: LucideIcons.logOut,
                        title: 'Logout',
                        subtitle: 'Are you sure you want to logout?',
                        confirmText: 'Confirm',
                        onConfirm: () async {
                          await ref.read(userRepositoryProvider).clearCache();
                          await ref.read(authRepositoryProvider).signOut();
                          if (context.mounted) context.go('/login');
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.w),
                      ),
                    ),
                    icon: Icon(LucideIcons.logOut, size: 17.w),
                    label: Text(
                      'Logout',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String count;
  final String label;
  final VoidCallback onTap;

  const _StatCard({
    required this.count,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(14.w),
          border: Border.all(
            color: context.isDarkMode
                ? context.borderColor
                : const Color(0xFFF0EAE4),
          ),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: context.primaryTextColor,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11.5.sp,
                color: context.secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: context.primaryTextColor,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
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
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xFFF4F2F0),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 17.w, color: context.primaryTextColor),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: context.primaryTextColor,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10.5.sp,
                        color: context.secondaryTextColor,
                      ),
                    ),
                ],
              ),
            ),
            const FigmaChevronCircle(),
          ],
        ),
      ),
    );
  }
}
