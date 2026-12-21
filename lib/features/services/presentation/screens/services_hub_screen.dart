import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class ServicesHubScreen extends StatefulWidget {
  const ServicesHubScreen({super.key});

  @override
  State<ServicesHubScreen> createState() => _ServicesHubScreenState();
}

class _ServicesHubScreenState extends State<ServicesHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const _buySellServices = [
    _ServiceCircleItem(
      title: 'Legal Search &\nValuation',
      iconAsset: FigmaAssets.icSvcLegal,
      route: '/services/legal',
    ),
    _ServiceCircleItem(
      title: 'Home Loan\nAssistance',
      iconAsset: FigmaAssets.icSvcLoan,
      route: '/services/loan',
    ),
    _ServiceCircleItem(
      title: 'Transaction\nSupport',
      iconAsset: FigmaAssets.icSvcTransaction,
      route: '/services/legal',
    ),
  ];

  static const _buildMoveServices = [
    _ServiceCircleItem(
      title: 'Construction\nMaterials',
      iconAsset: FigmaAssets.icSvcMaterials,
      route: '/services/marketplace',
    ),
    _ServiceCircleItem(
      title: 'Architect\nServices',
      iconAsset: FigmaAssets.icSvcArchitect,
      route: '/services/construction?service=Architecture',
    ),
    _ServiceCircleItem(
      title: 'Civil\nContractors',
      iconAsset: FigmaAssets.icSvcCivil,
      route: '/services/construction?service=Construction',
    ),
    _ServiceCircleItem(
      title: 'Interior\nSolutions',
      iconAsset: FigmaAssets.icSvcInterior,
      route: '/services/construction?service=Interiors',
    ),
    _ServiceCircleItem(
      title: 'Movers &\nPackers',
      iconAsset: FigmaAssets.icSvcMovers,
      route: '/services/movers',
    ),
    _ServiceCircleItem(
      title: 'Plumbing\nServices',
      iconAsset: FigmaAssets.icSvcPlumbing,
      route: '/services/other?category=Plumbing%20fitting%20%26%20service',
    ),
    _ServiceCircleItem(
      title: 'Electrical\nServices',
      iconAsset: FigmaAssets.icSvcElectrical,
      route: '/services/other?category=Electrical%20fitting%20%26%20services',
    ),
  ];

  static const _trackingShortcuts = [
    _TrackingShortcut(
      title: 'Legal Title Search · LS-1102',
      subtitle: 'Query raised',
      iconAsset: FigmaAssets.icSvcLegal,
    ),
    _TrackingShortcut(
      title: 'Home Loan · HL-5521',
      subtitle: 'Verification',
      iconAsset: FigmaAssets.icSvcLoan,
    ),
    _TrackingShortcut(
      title: 'Order #MB-7781',
      subtitle: 'Dispatched',
      iconAsset: FigmaAssets.icSvcMaterials,
    ),
    _TrackingShortcut(
      title: 'Plumbing · HS-8812',
      subtitle: 'Scheduled Sat',
      iconAsset: FigmaAssets.icSvcPlumbing,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_ServiceCircleItem> _filter(List<_ServiceCircleItem> items) {
    if (_query.trim().isEmpty) return items;
    final q = _query.toLowerCase();
    return items.where((s) => s.title.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final buySell = _filter(_buySellServices);
    final buildMove = _filter(_buildMoveServices);

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: 'Our Services',
            showBack: false,
            tall: true,
            trailing: FigmaMapCircleButton(
              onTap: () => context.go('/explore'),
            ),
            bottom: FigmaSearchBar(
              hint: 'Search services...',
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 28.h),
              children: [
                // Exact Figma Dark Hero Banner with 3D house + tools PNG
                Container(
                  padding: EdgeInsets.fromLTRB(18.w, 18.h, 14.w, 18.h),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF474747), Color(0xFF1F1F1F)],
                    ),
                    borderRadius: BorderRadius.circular(16.w),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'All Services Under One App',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15.5.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'Everything you need to buy, sell\n& build',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11.5.sp,
                                color: Colors.white.withValues(alpha: 0.78),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Image.asset(
                        FigmaAssets.imgServicesTools,
                        width: 74.w,
                        height: 64.h,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),

                if (buySell.isNotEmpty) ...[
                  SizedBox(height: 22.h),
                  Text(
                    'Buy & Sell Support',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  _buildCircleGrid(context, buySell, isDark),
                ],

                if (buildMove.isNotEmpty) ...[
                  SizedBox(height: 22.h),
                  Text(
                    'Build & Move',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  _buildCircleGrid(context, buildMove, isDark),
                ],

                SizedBox(height: 22.h),
                Text(
                  'Buying support',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w700,
                    color: context.primaryTextColor,
                  ),
                ),
                SizedBox(height: 12.h),
                ..._trackingShortcuts.map(
                  (item) => GestureDetector(
                    onTap: () => context.push('/services/tracking'),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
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
                      child: Row(
                        children: [
                          Container(
                            width: 40.w,
                            height: 40.w,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : const Color(0xFFF4F2F0),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Image.asset(
                              item.iconAsset,
                              width: 20.w,
                              height: 20.w,
                              fit: BoxFit.contain,
                              color: isDark ? Colors.white : null,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: context.primaryTextColor,
                                  ),
                                ),
                                Text(
                                  item.subtitle,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11.sp,
                                    color: context.secondaryTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 16.w,
                            color: context.secondaryTextColor,
                          ),
                        ],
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

  Widget _buildCircleGrid(
    BuildContext context,
    List<_ServiceCircleItem> items,
    bool isDark,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 0.86,
      ),
      itemBuilder: (context, idx) {
        final s = items[idx];
        return GestureDetector(
          onTap: () => context.push(s.route),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDark : const Color(0xFFF3F1EE),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  s.iconAsset,
                  width: 30.w,
                  height: 30.w,
                  fit: BoxFit.contain,
                  color: isDark ? Colors.white : null,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                s.title,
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
    );
  }
}

class _ServiceCircleItem {
  final String title;
  final String iconAsset;
  final String route;

  const _ServiceCircleItem({
    required this.title,
    required this.iconAsset,
    required this.route,
  });
}

class _TrackingShortcut {
  final String title;
  final String subtitle;
  final String iconAsset;

  const _TrackingShortcut({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
  });
}
