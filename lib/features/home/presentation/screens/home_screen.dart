import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/currency_utils.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';
import 'package:sampatti_bazar/features/properties/domain/property_model.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedCategory = 'Buy';

  static const _localities = [
    _LocalityCardData('Vijay Nagar', FigmaAssets.localityVijayNagar),
    _LocalityCardData('Rau', FigmaAssets.localityRau),
    _LocalityCardData('Bhawarkua', FigmaAssets.localityBhawarkua),
  ];

  static const _services = [
    _HomeServiceData(
      'Construction\nMaterials',
      FigmaAssets.icSvcMaterials,
      '/services/marketplace',
    ),
    _HomeServiceData(
      'Home Loan\nAssistance',
      FigmaAssets.icSvcLoan,
      '/services/loan',
    ),
    _HomeServiceData(
      'Legal Search &\nValuation',
      FigmaAssets.icSvcLegal,
      '/services/legal',
    ),
    _HomeServiceData(
      'Architect\nServices',
      FigmaAssets.icSvcArchitect,
      '/services/construction?service=Architecture',
    ),
    _HomeServiceData(
      'Movers &\nPackers',
      FigmaAssets.icSvcMovers,
      '/services/movers',
    ),
    _HomeServiceData(
      'Interior\nSolutions',
      FigmaAssets.icSvcInterior,
      '/services/construction?service=Interiors',
    ),
  ];

  List<PropertyModel> _filterByCategory(List<PropertyModel> all) {
    final filtered = all.where((p) {
      final lt = p.type.toLowerCase();
      final pt = p.propertyType.toLowerCase();
      if (_selectedCategory == 'Rent') {
        return lt.contains('rent');
      }
      if (_selectedCategory == 'Plots') {
        return pt.contains('plot') || pt.contains('land');
      }
      return lt.contains('buy') || lt.contains('sell') || lt.isEmpty;
    }).toList();
    return filtered.isNotEmpty ? filtered : all;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final userAsync = ref.watch(currentUserDataProvider);
    final user = userAsync.value;
    final propertiesAsync = ref.watch(propertiesStreamProvider);
    final savedAsync = user != null
        ? ref.watch(savedPropertiesProvider(user.uid))
        : const AsyncValue<List<PropertyModel>>.data([]);
    final savedIds =
        savedAsync.value?.map((p) => p.id).toSet() ?? <String>{};

    final cityLabel = (user?.location != null && user!.location!.isNotEmpty)
        ? user.location!
        : 'Indore, Madhya Pradesh';

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: CustomScrollView(
        slivers: [
          // Exact Figma Tall Warm Peach Wavy Header
          SliverToBoxAdapter(
            child: ClipRRect(
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(24.w)),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [AppTheme.cardDark, AppTheme.surfaceDark]
                        : [const Color(0xFFFFFAF7), const Color(0xFFFFEEE2)],
                  ),
                ),
                child: Stack(
                  children: [
                    if (!isDark)
                      Positioned.fill(
                        child: Image.asset(
                          FigmaAssets.headerWaveTall,
                          fit: BoxFit.cover,
                          alignment: Alignment.bottomCenter,
                        ),
                      ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Location + Orange Notification Bell
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Your location',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 11.sp,
                                          color: context.secondaryTextColor,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Row(
                                        children: [
                                          Icon(
                                            LucideIcons.mapPin,
                                            size: 13.w,
                                            color: AppTheme.primaryOrange,
                                          ),
                                          SizedBox(width: 4.w),
                                          Flexible(
                                            child: Text(
                                              cityLabel,
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w600,
                                                color: context.primaryTextColor,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                FigmaNotificationBell(
                                  onTap: () => context.push('/notifications'),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            // Headline
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 22.sp,
                                  color: context.primaryTextColor,
                                  height: 1.28,
                                ),
                                children: const [
                                  TextSpan(
                                    text: 'Find ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Property Without\nBrokerage',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 14.h),
                            // Search bar with filter icon
                            FigmaSearchBar(
                              hint: 'Search homes, plots, localities...',
                              readOnly: true,
                              onTap: () => context.go('/explore'),
                              onFilterTap: () => context.go('/explore'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 28.h),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 4 Square Action Tiles: Buy | Rent | Plots | Map
                Row(
                  children: [
                    Expanded(
                      child: _ActionTile(
                        label: 'Buy',
                        iconAsset: FigmaAssets.icBuy,
                        selected: _selectedCategory == 'Buy',
                        onTap: () => setState(() => _selectedCategory = 'Buy'),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _ActionTile(
                        label: 'Rent',
                        iconAsset: FigmaAssets.icRent,
                        selected: _selectedCategory == 'Rent',
                        onTap: () => setState(() => _selectedCategory = 'Rent'),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _ActionTile(
                        label: 'Plots',
                        iconAsset: FigmaAssets.icPlots,
                        selected: _selectedCategory == 'Plots',
                        onTap: () =>
                            setState(() => _selectedCategory = 'Plots'),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _ActionTile(
                        label: 'Map',
                        iconAsset: FigmaAssets.icMap,
                        selected: false,
                        onTap: () => context.go('/explore'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 22.h),

                // Popular Localities
                _SectionHeader(
                  title: 'Popular Localities',
                  onSeeAll: () => context.go('/explore'),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: List.generate(_localities.length, (i) {
                    final loc = _localities[i];
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i < _localities.length - 1 ? 10.w : 0,
                        ),
                        child: GestureDetector(
                          onTap: () => context.go('/explore'),
                          child: AspectRatio(
                            aspectRatio: 0.98,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14.w),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    loc.imageAsset,
                                    fit: BoxFit.cover,
                                  ),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.7),
                                        ],
                                        stops: const [0.45, 1.0],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 8.w,
                                    right: 6.w,
                                    bottom: 8.h,
                                    child: Text(
                                      loc.name,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: 20.h),

                // Exact Figma ZERO BROKERAGE Banner with 100% TRUST Gold Medal
                GestureDetector(
                  onTap: () => context.go('/explore'),
                  child: Image.asset(
                    FigmaAssets.bannerZeroBrokerage,
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: 22.h),

                // Near by You
                _SectionHeader(
                  title: 'Near by You',
                  onSeeAll: () => context.go('/explore'),
                ),
                SizedBox(height: 12.h),
                propertiesAsync.when(
                  loading: () => Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 28.h),
                      child: const CircularProgressIndicator(
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                  ),
                  error: (_, _) => _buildEmptyPropertiesCard(context),
                  data: (allProps) {
                    final props = _filterByCategory(allProps);
                    if (props.isEmpty) {
                      return _buildEmptyPropertiesCard(context);
                    }
                    final display = props.take(4).toList();
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: display.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 12.h,
                        childAspectRatio: 0.78,
                      ),
                      itemBuilder: (context, idx) {
                        final p = display[idx];
                        final isSaved = savedIds.contains(p.id);
                        return FigmaPropertyCard(
                          imageUrl: p.imageUrls.isNotEmpty
                              ? p.imageUrls.first
                              : '',
                          fallbackIndex: idx,
                          priceLabel: CurrencyUtils.formatPrice(p.price),
                          location: '${p.areaName ?? p.location}, ${p.city}',
                          bhkLabel: p.title.toLowerCase().contains('1 rk')
                              ? '1 RK'
                              : p.title.toLowerCase().contains('4+ bhk')
                                  ? '4+ BHK'
                                  : p.bedrooms > 0
                                      ? '${p.bedrooms} BHK'
                                      : p.propertyType,
                          areaLabel: '${p.areaSqFt.toInt()} sq.ft.',
                          isVerified: p.isVerified,
                          isSaved: isSaved,
                          onTap: () =>
                              context.push('/properties/detail/${p.id}'),
                          onSaveTap: () {
                            if (user != null) {
                              ref
                                  .read(propertyRepositoryProvider)
                                  .toggleSaveProperty(user.uid, p.id);
                            }
                          },
                        );
                      },
                    );
                  },
                ),
                SizedBox(height: 24.h),

                // Services 3x2 Circular Icon Grid matching Figma exactly
                _SectionHeader(
                  title: 'Services',
                  onSeeAll: () => context.go('/services'),
                ),
                SizedBox(height: 14.h),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _services.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 16.h,
                    childAspectRatio: 0.88,
                  ),
                  itemBuilder: (context, idx) {
                    final svc = _services[idx];
                    return GestureDetector(
                      onTap: () => context.push(svc.route),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 62.w,
                            height: 62.w,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.cardDark
                                  : const Color(0xFFF3F1EE),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Image.asset(
                              svc.iconAsset,
                              width: 30.w,
                              height: 30.w,
                              fit: BoxFit.contain,
                              color: isDark ? Colors.white : null,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            svc.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: context.primaryTextColor,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                SizedBox(height: 24.h),

                // Subtle Post Property CTA card
                GestureDetector(
                  onTap: () => context.push('/add-property'),
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.cardDark
                          : const Color(0xFFFFF3EA),
                      borderRadius: BorderRadius.circular(16.w),
                      border: Border.all(
                        color: AppTheme.primaryOrange.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44.w,
                          height: 44.w,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryOrange,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            LucideIcons.circlePlus,
                            color: Colors.white,
                            size: 22.w,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'List Your Property Free',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: context.primaryTextColor,
                                ),
                              ),
                              Text(
                                'Sell or rent directly to verified buyers',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11.sp,
                                  color: context.secondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 7.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryOrange,
                            borderRadius: BorderRadius.circular(20.w),
                          ),
                          child: Text(
                            'Post Free',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildEmptyPropertiesCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16.w),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.house, size: 32.w, color: AppTheme.primaryOrange),
          SizedBox(height: 8.h),
          Text(
            'No listings in this category yet',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w600,
              color: context.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String label;
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  const _ActionTile({
    required this.label,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 82.h,
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primaryOrange
              : (isDark ? AppTheme.cardDark : Colors.white),
          borderRadius: BorderRadius.circular(14.w),
          border: Border.all(
            color: selected
                ? AppTheme.primaryOrange
                : (isDark ? context.borderColor : const Color(0xFFF0EAE4)),
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? AppTheme.primaryOrange.withValues(alpha: 0.22)
                  : Colors.black.withValues(alpha: 0.025),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              iconAsset,
              width: 30.w,
              height: 30.w,
              fit: BoxFit.contain,
              color: selected
                  ? Colors.white
                  : (isDark ? Colors.white : AppTheme.navyDark),
            ),
            SizedBox(height: 6.h),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : context.primaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;

  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16.5.sp,
            fontWeight: FontWeight.w700,
            color: context.primaryTextColor,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            'See All',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w500,
              color: AppTheme.primaryOrange,
            ),
          ),
        ),
      ],
    );
  }
}

class _LocalityCardData {
  final String name;
  final String imageAsset;
  const _LocalityCardData(this.name, this.imageAsset);
}

class _HomeServiceData {
  final String label;
  final String iconAsset;
  final String route;
  const _HomeServiceData(this.label, this.iconAsset, this.route);
}
