import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';

/// All exported @3x PNG assets straight from the Sampatti Bazar Figma file.
class FigmaAssets {
  static const String _base = 'assets/images/figma';

  static const String splashLogo = '$_base/splash_logo.png';
  static const String onboardBg1 = '$_base/onboard_bg_1.png';
  static const String onboardBg2 = '$_base/onboard_bg_2.png';
  static const String onboardBg3 = '$_base/onboard_bg_3.png';
  static const String onboardOval1 = '$_base/onboard_oval_1.png';
  static const String onboardOval2 = '$_base/onboard_oval_2.png';
  static const String onboardOval3 = '$_base/onboard_oval_3.png';

  static const String headerWaveTall = '$_base/header_wave_tall.png';
  static const String headerWaveCompact = '$_base/header_wave_compact.png';
  static const String headerWaveProfile = '$_base/header_wave_profile.png';

  static const String icGoogle = '$_base/ic_google.png';
  static const String icBuy = '$_base/ic_buy.png';
  static const String icRent = '$_base/ic_rent.png';
  static const String icPlots = '$_base/ic_plots.png';
  static const String icMap = '$_base/ic_map.png';
  static const String icMapWhite = '$_base/ic_map_white.png';
  static const String icBellWhite = '$_base/ic_bell_white.png';
  static const String icFilterSliders = '$_base/ic_filter_sliders.png';

  static const String localityVijayNagar = '$_base/locality_vijay_nagar.png';
  static const String localityRau = '$_base/locality_rau.png';
  static const String localityBhawarkua = '$_base/locality_bhawarkua.png';
  static const String bannerZeroBrokerage = '$_base/banner_zero_brokerage.png';

  static const List<String> propertyFallbacks = [
    '$_base/prop_fallback_1.png',
    '$_base/prop_fallback_2.png',
    '$_base/prop_fallback_3.png',
    '$_base/prop_fallback_4.png',
  ];

  static const String icSvcMaterials = '$_base/ic_svc_materials.png';
  static const String icSvcLoan = '$_base/ic_svc_loan.png';
  static const String icSvcLegal = '$_base/ic_svc_legal.png';
  static const String icSvcTransaction = '$_base/ic_svc_transaction.png';
  static const String icSvcArchitect = '$_base/ic_svc_architect.png';
  static const String icSvcCivil = '$_base/ic_svc_civil.png';
  static const String icSvcInterior = '$_base/ic_svc_interior.png';
  static const String icSvcMovers = '$_base/ic_svc_movers.png';
  static const String icSvcPlumbing = '$_base/ic_svc_plumbing.png';
  static const String icSvcElectrical = '$_base/ic_svc_electrical.png';
  static const String imgServicesTools = '$_base/img_services_tools.png';

  static const String icWhatsapp = '$_base/ic_whatsapp.png';
  static const String icChatSupport = '$_base/ic_chat_support.png';
  static const String avatarDefault = '$_base/avatar_default.png';
}

/// Exact Figma Sampattibazar official logo asset
class SampattiLogo extends StatelessWidget {
  final double fontSize;
  final bool showTagline;

  const SampattiLogo({
    super.key,
    this.fontSize = 30,
    this.showTagline = true,
  });

  @override
  Widget build(BuildContext context) {
    final width = (fontSize * 7.4).w;
    return Image.asset(
      FigmaAssets.splashLogo,
      width: width,
      fit: BoxFit.contain,
    );
  }
}

/// Signature Figma warm peach wavy header used across all inner screens
class FigmaWarmHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Widget? bottom;
  final bool showBack;
  final bool tall;

  const FigmaWarmHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.bottom,
    this.showBack = true,
    this.tall = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(22.w)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [AppTheme.cardDark, AppTheme.surfaceDark]
                : [const Color(0xFFFFFAF7), const Color(0xFFFFEFE3)],
          ),
        ),
        child: Stack(
          children: [
            if (!isDark)
              Positioned.fill(
                child: Image.asset(
                  tall
                      ? FigmaAssets.headerWaveTall
                      : FigmaAssets.headerWaveCompact,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (showBack) ...[
                          GestureDetector(
                            onTap: onBack ?? () => Navigator.of(context).maybePop(),
                            child: Container(
                              width: 30.w,
                              height: 30.w,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : const Color(0xFFFEECE0),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                LucideIcons.chevronLeft,
                                size: 18.w,
                                color: context.primaryTextColor,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                        ],
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: showBack ? 16.sp : 22.sp,
                              fontWeight:
                                  showBack ? FontWeight.w600 : FontWeight.w700,
                              color: context.primaryTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                    if (bottom != null) ...[
                      SizedBox(height: 14.h),
                      bottom!,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular orange notification bell button using exact Figma asset
class FigmaNotificationBell extends StatelessWidget {
  final VoidCallback onTap;
  final bool hasUnread;

  const FigmaNotificationBell({
    super.key,
    required this.onTap,
    this.hasUnread = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: const BoxDecoration(
          color: AppTheme.primaryOrange,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Image.asset(
          FigmaAssets.icBellWhite,
          width: 18.w,
          height: 20.w,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// Circular orange map button from Figma Explore & Services headers
class FigmaMapCircleButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isMapActive;

  const FigmaMapCircleButton({
    super.key,
    required this.onTap,
    this.isMapActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: isMapActive ? AppTheme.navyDark : AppTheme.primaryOrange,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: isMapActive
            ? Icon(LucideIcons.layoutGrid, color: Colors.white, size: 18.w)
            : Image.asset(
                FigmaAssets.icMapWhite,
                width: 19.w,
                height: 19.w,
                fit: BoxFit.contain,
              ),
      ),
    );
  }
}

/// Pill search bar with soft circular filter sliders icon matching Figma
class FigmaSearchBar extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final bool readOnly;

  const FigmaSearchBar({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onTap,
    this.onFilterTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(28.w),
        border: Border.all(
          color: isDark ? context.borderColor : const Color(0xFFF0EAE4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 14.w),
          Icon(
            LucideIcons.search,
            size: 18.w,
            color: isDark ? context.secondaryTextColor : AppTheme.navyDark,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              onTap: onTap,
              onChanged: onChanged,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12.5.sp,
                color: context.primaryTextColor,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5.sp,
                  color: context.secondaryTextColor.withValues(alpha: 0.7),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (onFilterTap != null) ...[
            GestureDetector(
              onTap: onFilterTap,
              child: Container(
                margin: EdgeInsets.only(right: 6.w),
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : const Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  FigmaAssets.icFilterSliders,
                  width: 16.w,
                  height: 16.w,
                  color: isDark ? Colors.white70 : null,
                ),
              ),
            ),
          ] else
            SizedBox(width: 14.w),
        ],
      ),
    );
  }
}

/// Soft peach circular chevron button used in Profile / Help / Settings lists
class FigmaChevronCircle extends StatelessWidget {
  const FigmaChevronCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26.w,
      height: 26.w,
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppTheme.primaryOrange.withValues(alpha: 0.16)
            : const Color(0xFFFEECE0),
        shape: BoxShape.circle,
      ),
      child: Icon(
        LucideIcons.chevronRight,
        size: 14.w,
        color: context.isDarkMode ? AppTheme.primaryOrange : AppTheme.navyDark,
      ),
    );
  }
}

/// Exact Figma Property Card (inset rounded photo, green Verified pill, heart, price, location, BHK/area)
class FigmaPropertyCard extends StatelessWidget {
  final String imageUrl;
  final String priceLabel;
  final String location;
  final String bhkLabel;
  final String areaLabel;
  final bool isVerified;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback? onSaveTap;
  final double? width;
  final int fallbackIndex;

  const FigmaPropertyCard({
    super.key,
    required this.imageUrl,
    required this.priceLabel,
    required this.location,
    required this.bhkLabel,
    required this.areaLabel,
    this.isVerified = true,
    this.isSaved = false,
    required this.onTap,
    this.onSaveTap,
    this.width,
    this.fallbackIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = FigmaAssets.propertyFallbacks[
        fallbackIndex % FigmaAssets.propertyFallbacks.length];
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(14.w),
          border: Border.all(
            color: context.isDarkMode
                ? context.borderColor
                : const Color(0xFFF2ECE6),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Inset rounded image matching Figma exactly
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 8.w, 8.w, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.w),
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1.42,
                      child: imageUrl.isNotEmpty
                          ? Image(
                              image: CachedNetworkImageProvider(imageUrl),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Image.asset(
                                fallbackAsset,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Image.asset(
                              fallbackAsset,
                              fit: BoxFit.cover,
                            ),
                    ),
                    if (isVerified)
                      Positioned(
                        top: 6.w,
                        left: 6.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.5.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F8EE),
                            borderRadius: BorderRadius.circular(20.w),
                          ),
                          child: Text(
                            'Verified',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.verifiedGreen,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 6.w,
                      right: 6.w,
                      child: GestureDetector(
                        onTap: onSaveTap,
                        child: Container(
                          width: 24.w,
                          height: 24.w,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isSaved ? Icons.favorite : Icons.favorite_border,
                            size: 13.w,
                            color: isSaved
                                ? AppTheme.primaryOrange
                                : AppTheme.navyDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Details
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    priceLabel,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Icon(
                        LucideIcons.mapPin,
                        size: 10.5.w,
                        color: context.secondaryTextColor,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          location,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10.sp,
                            color: context.secondaryTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Divider(
                    height: 1,
                    color: context.isDarkMode
                        ? context.borderColor
                        : const Color(0xFFF3EFEA),
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        bhkLabel,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: context.secondaryTextColor,
                        ),
                      ),
                      Text(
                        areaLabel,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: context.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Exact Figma Green-Check Success Modal
Future<void> showFigmaSuccessDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String primaryButtonText,
  required VoidCallback onPrimaryTap,
  String? secondaryButtonText,
  VoidCallback? onSecondaryTap,
}) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: ctx.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.w),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: const BoxDecoration(
                color: AppTheme.verifiedGreenBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.circleCheck,
                color: AppTheme.verifiedGreen,
                size: 34.w,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: ctx.primaryTextColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12.5.sp,
                color: ctx.secondaryTextColor,
                height: 1.45,
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 46.h,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onPrimaryTap();
                },
                child: Text(primaryButtonText),
              ),
            ),
            if (secondaryButtonText != null) ...[
              SizedBox(height: 10.h),
              SizedBox(
                width: double.infinity,
                height: 44.h,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onSecondaryTap?.call();
                  },
                  child: Text(secondaryButtonText),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Exact Figma Confirmation Modal (Logout / Delete Account)
Future<void> showFigmaConfirmDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String subtitle,
  required String confirmText,
  required VoidCallback onConfirm,
  Color? iconColor,
  Color? confirmColor,
}) {
  final tint = iconColor ?? const Color(0xFFDC2626);
  final btnColor = confirmColor ?? AppTheme.primaryOrange;
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: ctx.cardColor,
      insetPadding: EdgeInsets.symmetric(horizontal: 18.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.w),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 22.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58.w,
              height: 58.w,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: tint, size: 26.w),
            ),
            SizedBox(height: 14.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 21.sp,
                fontWeight: FontWeight.w700,
                color: ctx.primaryTextColor,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12.sp,
                color: ctx.secondaryTextColor,
                height: 1.45,
              ),
            ),
            SizedBox(height: 22.h),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44.h,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ctx.primaryTextColor,
                        side: BorderSide(
                          color: ctx.isDarkMode
                              ? ctx.borderColor
                              : const Color(0xFFEAEAEA),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.w),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: SizedBox(
                    height: 44.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: btnColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.w),
                        ),
                      ),
                      child: Text(
                        confirmText,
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
          ],
        ),
      ),
    ),
  );
}
