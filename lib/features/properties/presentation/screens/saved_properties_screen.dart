import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/currency_utils.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class SavedPropertiesScreen extends ConsumerStatefulWidget {
  const SavedPropertiesScreen({super.key});

  @override
  ConsumerState<SavedPropertiesScreen> createState() =>
      _SavedPropertiesScreenState();
}

class _SavedPropertiesScreenState extends ConsumerState<SavedPropertiesScreen> {
  final Set<String> _compareSelected = {};
  final Map<String, bool> _priceAlerts = {};
  bool _savedSearchAlert = true;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final user = ref.watch(currentUserDataProvider).value;
    final savedAsync = user != null
        ? ref.watch(savedPropertiesProvider(user.uid))
        : const AsyncValue.data([]);

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: 'Saved Properties',
            onBack: () => context.canPop() ? context.pop() : context.go('/home'),
            trailing: GestureDetector(
              onTap: () => context.go('/explore'),
              child: Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDark : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? context.borderColor
                        : const Color(0xFFECE6E0),
                  ),
                ),
                child: Icon(
                  LucideIcons.shuffle,
                  size: 15.w,
                  color: context.primaryTextColor,
                ),
              ),
            ),
          ),
          Expanded(
            child: savedAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryOrange),
              ),
              error: (_, _) => Center(
                child: Text(
                  'Unable to load saved properties',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: context.secondaryTextColor,
                  ),
                ),
              ),
              data: (properties) {
                if (properties.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(28.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72.w,
                            height: 72.w,
                            decoration: const BoxDecoration(
                              color: AppTheme.softPeach,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.heart,
                              size: 32.w,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No Saved Properties Yet',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w700,
                              color: context.primaryTextColor,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Tap the heart icon on any listing to save it here for quick comparison.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.5.sp,
                              color: context.secondaryTextColor,
                              height: 1.5,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          SizedBox(
                            height: 44.h,
                            child: ElevatedButton(
                              onPressed: () => context.go('/explore'),
                              child: const Text('Explore Properties'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 28.h),
                  children: [
                    ...List.generate(properties.length, (idx) {
                      final p = properties[idx];
                      final isChecked = _compareSelected.contains(p.id);
                      final alertOn = _priceAlerts[p.id] ?? true;
                      final fallback = FigmaAssets.propertyFallbacks[
                          idx % FigmaAssets.propertyFallbacks.length];
                      return GestureDetector(
                        onTap: () =>
                            context.push('/properties/detail/${p.id}'),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 14.h),
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: context.cardColor,
                            borderRadius: BorderRadius.circular(16.w),
                            border: Border.all(
                              color: isDark
                                  ? context.borderColor
                                  : const Color(0xFFF0EAE4),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Rounded photo with compare checkbox top-left
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12.w),
                                    child: Stack(
                                      children: [
                                        SizedBox(
                                          width: 112.w,
                                          height: 98.h,
                                          child: p.imageUrls.isNotEmpty
                                              ? Image(
                                                  image: CachedNetworkImageProvider(p.imageUrls.first),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) =>
                                                      Image.asset(
                                                    fallback,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : Image.asset(
                                                  fallback,
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                        Positioned(
                                          top: 6.w,
                                          left: 6.w,
                                          child: GestureDetector(
                                            onTap: () => setState(() {
                                              if (isChecked) {
                                                _compareSelected.remove(p.id);
                                              } else {
                                                _compareSelected.add(p.id);
                                              }
                                            }),
                                            child: Container(
                                              width: 20.w,
                                              height: 20.w,
                                              decoration: BoxDecoration(
                                                color: isChecked
                                                    ? AppTheme.primaryOrange
                                                    : Colors.black
                                                        .withValues(alpha: 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(5.w),
                                                border: Border.all(
                                                  color: isChecked
                                                      ? AppTheme.primaryOrange
                                                      : Colors.white,
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: isChecked
                                                  ? Icon(
                                                      Icons.check,
                                                      size: 13.w,
                                                      color: Colors.white,
                                                    )
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8.w,
                                                vertical: 3.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.verifiedGreenBg,
                                                borderRadius:
                                                    BorderRadius.circular(20.w),
                                              ),
                                              child: Text(
                                                p.propertyType.isNotEmpty
                                                    ? p.propertyType
                                                    : 'Independent House',
                                                style: TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontSize: 9.5.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppTheme.verifiedGreen,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                if (user != null) {
                                                  ref
                                                      .read(
                                                        propertyRepositoryProvider,
                                                      )
                                                      .toggleSaveProperty(
                                                        user.uid,
                                                        p.id,
                                                      );
                                                }
                                              },
                                              child: Icon(
                                                Icons.favorite,
                                                size: 18.w,
                                                color: AppTheme.primaryOrange,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 6.h),
                                        Text(
                                          p.title,
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13.5.sp,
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
                                              size: 11.w,
                                              color: context.secondaryTextColor,
                                            ),
                                            SizedBox(width: 3.w),
                                            Expanded(
                                              child: Text(
                                                '${p.areaName ?? p.location}, ${p.city}',
                                                style: TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontSize: 10.5.sp,
                                                  color: context
                                                      .secondaryTextColor,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          CurrencyUtils.formatPrice(p.price),
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w700,
                                            color: context.primaryTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10.h),
                              Divider(height: 1, color: context.borderColor),
                              SizedBox(height: 6.h),
                              Row(
                                children: [
                                  Icon(
                                    LucideIcons.pencil,
                                    size: 12.w,
                                    color: context.secondaryTextColor,
                                  ),
                                  SizedBox(width: 5.w),
                                  Expanded(
                                    child: Text(
                                      'Add a note...',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 10.5.sp,
                                        color: context.secondaryTextColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 16.h,
                                    color: context.borderColor,
                                  ),
                                  SizedBox(width: 8.w),
                                  Icon(
                                    LucideIcons.bell,
                                    size: 13.w,
                                    color: context.secondaryTextColor,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    'Price drop alert',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10.5.sp,
                                      color: context.secondaryTextColor,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Transform.scale(
                                    scale: 0.78,
                                    child: Switch(
                                      value: alertOn,
                                      activeThumbColor: Colors.white,
                                      activeTrackColor: AppTheme.primaryOrange,
                                      onChanged: (v) => setState(
                                        () => _priceAlerts[p.id] = v,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // Bottom Saved Search Card matching Figma
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16.w),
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
                            'Saved search: 3 BHK in ${user?.location ?? 'Indore'}, ₹50–80 L',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: context.primaryTextColor,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${properties.length} saved matches this week',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.sp,
                              color: context.secondaryTextColor,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Icon(
                                LucideIcons.bell,
                                size: 14.w,
                                color: context.secondaryTextColor,
                              ),
                              SizedBox(width: 6.w),
                              Expanded(
                                child: Text(
                                  'Alerts: Daily · WhatsApp',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11.5.sp,
                                    color: context.secondaryTextColor,
                                  ),
                                ),
                              ),
                              Switch(
                                value: _savedSearchAlert,
                                activeThumbColor: Colors.white,
                                activeTrackColor: AppTheme.primaryOrange,
                                onChanged: (v) =>
                                    setState(() => _savedSearchAlert = v),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          SizedBox(
                            width: double.infinity,
                            height: 44.h,
                            child: ElevatedButton(
                              onPressed: () => context.go('/explore'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryOrange,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24.w),
                                ),
                              ),
                              child: const Text('View Matches'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
