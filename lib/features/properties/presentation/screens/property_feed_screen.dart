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
import 'package:sampatti_bazar/features/properties/presentation/widgets/property_map_view.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class PropertyFeedScreen extends ConsumerStatefulWidget {
  const PropertyFeedScreen({super.key});

  @override
  ConsumerState<PropertyFeedScreen> createState() => _PropertyFeedScreenState();
}

class _PropertyFeedScreenState extends ConsumerState<PropertyFeedScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _gridController = ScrollController();
  String _searchQuery = '';
  String _selectedCategory = 'Buy';
  String _selectedSort = 'Relevance';
  bool _isMapView = false;

  // Filter sheet state
  String? _selectedBhk;
  String? _selectedPropertyType;
  RangeValues _priceRange = const RangeValues(0, 500);
  bool _verifiedOnly = false;
  bool _reraOnly = false;
  bool _withPhotosOnly = false;

  static const _categories = ['Buy', 'Rent', 'Plot'];
  static const _sortOptions = [
    'Relevance',
    'Verified first',
    'Newest first',
    'Price: Low to High',
    'Price: High to Low',
    'Price per sq.ft',
  ];

  @override
  void initState() {
    super.initState();
    _gridController.addListener(_onGridScroll);
  }

  // Subscribes to the next page once the user nears the end of a full page.
  void _onGridScroll() {
    if (!_gridController.hasClients) return;
    final position = _gridController.position;
    if (position.pixels < position.maxScrollExtent - 400) return;
    final loaded = ref.read(propertiesStreamProvider).value?.length ?? 0;
    final limit = ref.read(propertyFeedLimitProvider);
    if (loaded >= limit) {
      ref.read(propertyFeedLimitProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _gridController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<PropertyModel> _applyFilters(List<PropertyModel> all) {
    var list = all.where((p) {
      final lt = p.type.toLowerCase();
      final pt = p.propertyType.toLowerCase();
      if (_selectedCategory == 'Rent' && !lt.contains('rent')) return false;
      if (_selectedCategory == 'Plot' &&
          !(pt.contains('plot') || pt.contains('land'))) {
        return false;
      }
      if (_selectedCategory == 'Buy' && lt.contains('rent')) return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matches = p.title.toLowerCase().contains(q) ||
            p.location.toLowerCase().contains(q) ||
            (p.areaName?.toLowerCase().contains(q) ?? false) ||
            p.city.toLowerCase().contains(q) ||
            p.propertyType.toLowerCase().contains(q);
        if (!matches) return false;
      }

      if (_selectedPropertyType != null) {
        final tokens = _selectedPropertyType!
            .toLowerCase()
            .split('/')
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .toList();
        final matchesType = tokens.any((t) => pt.contains(t));
        if (!matchesType) return false;
      }

      if (_selectedBhk != null) {
        final titleLower = p.title.toLowerCase();
        if (_selectedBhk == '1 RK') {
          final isRk = titleLower.contains('1 rk') ||
              pt.contains('rk') ||
              (p.bedrooms == 0 && titleLower.contains('studio'));
          if (!isRk) return false;
        } else if (_selectedBhk == '5+ BHK') {
          final is5Plus = p.bedrooms >= 5 ||
              titleLower.contains('5+ bhk') ||
              titleLower.contains('4+ bhk');
          if (!is5Plus) return false;
        } else if (_selectedBhk == '4 BHK') {
          final is4 = p.bedrooms == 4 ||
              titleLower.contains('4 bhk') ||
              titleLower.contains('4+ bhk');
          if (!is4) return false;
        } else {
          final bhkNum =
              int.tryParse(_selectedBhk!.replaceAll(RegExp(r'\D'), ''));
          if (bhkNum != null &&
              (p.bedrooms != bhkNum || titleLower.contains('1 rk'))) {
            return false;
          }
        }
      }

      final priceLakhs = p.price / 100000.0;
      if (priceLakhs < _priceRange.start ||
          (_priceRange.end < 500 && priceLakhs > _priceRange.end)) {
        return false;
      }

      if (_verifiedOnly && !p.isVerified) return false;
      if (_reraOnly) {
        final hasRera = p.isVerified ||
            p.title.toLowerCase().contains('rera') ||
            p.description.toLowerCase().contains('rera') ||
            p.amenities.any((a) => a.toLowerCase().contains('rera'));
        if (!hasRera) return false;
      }
      if (_withPhotosOnly && p.imageUrls.isEmpty) return false;
      return true;
    }).toList();

    switch (_selectedSort) {
      case 'Verified first':
        list.sort((a, b) =>
            (b.isVerified ? 1 : 0)
                .compareTo(a.isVerified ? 1 : 0));
        break;
      case 'Newest first':
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'Price: Low to High':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: High to Low':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Price per sq.ft':
        list.sort((a, b) {
          final aRate = a.areaSqFt > 0 ? a.price / a.areaSqFt : a.price;
          final bRate = b.areaSqFt > 0 ? b.price / b.areaSqFt : b.price;
          return aRate.compareTo(bRate);
        });
        break;
    }
    return list;
  }

  void _openSortSheet() {
    String tempSort = _selectedSort;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 18.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(10.w),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Sort By',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: ctx.primaryTextColor,
                  ),
                ),
                SizedBox(height: 12.h),
                ..._sortOptions.map((opt) {
                  final selected = tempSort == opt;
                  return GestureDetector(
                    onTap: () => setSheetState(() => tempSort = opt),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 13.h,
                      ),
                      decoration: BoxDecoration(
                        color: ctx.cardColor,
                        borderRadius: BorderRadius.circular(12.w),
                        border: Border.all(
                          color: selected
                              ? AppTheme.primaryOrange
                              : (ctx.isDarkMode
                                  ? ctx.borderColor
                                  : const Color(0xFFECE6E0)),
                          width: selected ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 18.w,
                            height: 18.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? AppTheme.primaryOrange
                                    : const Color(0xFFD1D5DB),
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: selected
                                ? Container(
                                    width: 10.w,
                                    height: 10.w,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primaryOrange,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                : null,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            opt,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.5.sp,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: ctx.primaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                SizedBox(height: 8.h),
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() => _selectedSort = tempSort);
                      Navigator.of(ctx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.w),
                      ),
                    ),
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openFilterSheet() {
    String? tempBhk = _selectedBhk;
    String? tempType = _selectedPropertyType;
    RangeValues tempRange = _priceRange;
    bool tempVerified = _verifiedOnly;
    bool tempRera = _reraOnly;
    bool tempPhotos = _withPhotosOnly;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.scaffoldColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.88,
          maxChildSize: 0.95,
          builder: (_, scrollController) => Column(
            children: [
              FigmaWarmHeader(
                title: 'Filter',
                onBack: () => Navigator.of(ctx).pop(),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.all(16.w),
                  children: [
                    // Budget
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Budget',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w600,
                            color: ctx.primaryTextColor,
                          ),
                        ),
                        Text(
                          '₹${tempRange.start.toInt()} L – ${tempRange.end >= 500 ? '₹5 Cr+' : '₹${tempRange.end.toInt()} L'}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12.sp,
                            color: ctx.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: tempRange,
                      min: 0,
                      max: 500,
                      divisions: 50,
                      activeColor: AppTheme.primaryOrange,
                      inactiveColor: const Color(0xFFEAE4DE),
                      labels: RangeLabels(
                        '₹${tempRange.start.toInt()} L',
                        tempRange.end >= 500
                            ? '₹5 Cr+'
                            : '₹${tempRange.end.toInt()} L',
                      ),
                      onChanged: (v) => setSheetState(() => tempRange = v),
                    ),
                    SizedBox(height: 14.h),

                    // BHK
                    Text(
                      'BHK',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w600,
                        color: ctx.primaryTextColor,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children:
                          ['1 RK', '1 BHK', '2 BHK', '3 BHK', '4 BHK', '5+ BHK']
                              .map((b) {
                        final sel = tempBhk == b;
                        return _FilterPill(
                          label: b,
                          selected: sel,
                          onTap: () => setSheetState(
                            () => tempBhk = sel ? null : b,
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 18.h),

                    // Property Type
                    Text(
                      'Property Type',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w600,
                        color: ctx.primaryTextColor,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        'Apartment',
                        'Independent House',
                        'Villa',
                        'Plot / Land',
                        'Commercial',
                        'Farm House',
                      ].map((t) {
                        final sel = tempType == t;
                        return _FilterPill(
                          label: t,
                          selected: sel,
                          onTap: () => setSheetState(
                            () => tempType = sel ? null : t,
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 18.h),

                    // Verification Card
                    Text(
                      'Verification',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w600,
                        color: ctx.primaryTextColor,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: ctx.cardColor,
                        borderRadius: BorderRadius.circular(14.w),
                        border: Border.all(
                          color: ctx.isDarkMode
                              ? ctx.borderColor
                              : const Color(0xFFECE6E0),
                        ),
                      ),
                      child: Column(
                        children: [
                          _FilterSwitchRow(
                            label: 'Verified properties only',
                            value: tempVerified,
                            onChanged: (v) =>
                                setSheetState(() => tempVerified = v),
                          ),
                          _FilterSwitchRow(
                            label: 'RERA registered projects',
                            value: tempRera,
                            onChanged: (v) => setSheetState(() => tempRera = v),
                          ),
                          _FilterSwitchRow(
                            label: 'With photos',
                            value: tempPhotos,
                            onChanged: (v) =>
                                setSheetState(() => tempPhotos = v),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
              // Bottom Clear | Apply bar matching Figma
              Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
                decoration: BoxDecoration(
                  color: ctx.cardColor,
                  border: Border(top: BorderSide(color: ctx.borderColor)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44.h,
                          child: OutlinedButton(
                            onPressed: () {
                              setSheetState(() {
                                tempBhk = null;
                                tempType = null;
                                tempRange = const RangeValues(0, 500);
                                tempVerified = false;
                                tempRera = false;
                                tempPhotos = false;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: ctx.primaryTextColor,
                              side: BorderSide(color: ctx.borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.w),
                              ),
                            ),
                            child: const Text('Clear'),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: SizedBox(
                          height: 44.h,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedBhk = tempBhk;
                                _selectedPropertyType = tempType;
                                _priceRange = tempRange;
                                _verifiedOnly = tempVerified;
                                _reraOnly = tempRera;
                                _withPhotosOnly = tempPhotos;
                              });
                              Navigator.of(ctx).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryOrange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.w),
                              ),
                            ),
                            child: const Text('Apply'),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final propertiesAsync = ref.watch(propertiesStreamProvider);
    final user = ref.watch(currentUserDataProvider).value;
    final savedAsync = user != null
        ? ref.watch(savedPropertiesProvider(user.uid))
        : const AsyncValue<List<PropertyModel>>.data([]);
    final savedIds =
        savedAsync.value?.map((p) => p.id).toSet() ?? <String>{};
    final city = (user?.location != null && user!.location!.isNotEmpty)
        ? user.location!
        : 'Indore';

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          // Exact Figma Explore Properties Wave Header + Orange Map Circle Button
          FigmaWarmHeader(
            title: _isMapView ? 'Map View' : 'Explore Properties',
            showBack: _isMapView,
            onBack: () => setState(() => _isMapView = false),
            tall: !_isMapView,
            trailing: _isMapView
                ? null
                : FigmaMapCircleButton(
                    isMapActive: _isMapView,
                    onTap: () => setState(() => _isMapView = !_isMapView),
                  ),
            bottom: FigmaSearchBar(
              hint: 'Search homes, plots, localities...',
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              onFilterTap: _openFilterSheet,
            ),
          ),

          if (!_isMapView) ...[
            // Exact Figma Buy | Rent | Plot Rounded White Pill Bar
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
              child: Container(
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(14.w),
                  border: Border.all(
                    color: isDark
                        ? context.borderColor
                        : const Color(0xFFF0EAE4),
                  ),
                ),
                child: Row(
                  children: _categories.map((cat) {
                    final sel = _selectedCategory == cat;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 36.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: sel
                                ? AppTheme.primaryOrange
                                : (isDark
                                    ? Colors.transparent
                                    : const Color(0xFFFFFAF7)),
                            borderRadius: BorderRadius.circular(10.w),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.sp,
                              fontWeight:
                                  sel ? FontWeight.w600 : FontWeight.w500,
                              color: sel
                                  ? Colors.white
                                  : context.primaryTextColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],

          // Results / Map
          Expanded(
            child: propertiesAsync.when(
              skipLoadingOnReload: true,
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryOrange),
              ),
              error: (_, _) => Center(
                child: Text(
                  'Unable to load properties',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: context.secondaryTextColor,
                  ),
                ),
              ),
              data: (allProps) {
                final filtered = _applyFilters(allProps);
                // No grid to scroll (nothing matched, or map view): keep
                // widening the window so older matches are not missed.
                final limit = ref.watch(propertyFeedLimitProvider);
                if ((filtered.isEmpty || _isMapView) &&
                    allProps.length >= limit &&
                    limit < PropertyFeedLimit.maxAutoLoad) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      ref.read(propertyFeedLimitProvider.notifier).loadMore();
                    }
                  });
                }

                if (_isMapView) {
                  return PropertyMapView(properties: filtered);
                }

                return Column(
                  children: [
                    // Count + Orange Sort trigger row matching Figma
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 10.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${filtered.length} properties in $city',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.5.sp,
                              color: context.secondaryTextColor,
                            ),
                          ),
                          GestureDetector(
                            onTap: _openSortSheet,
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.arrowUpDown,
                                  size: 14.w,
                                  color: AppTheme.primaryOrange,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'Sort: $_selectedSort',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryOrange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.searchX,
                                    size: 38.w,
                                    color: AppTheme.primaryOrange,
                                  ),
                                  SizedBox(height: 10.h),
                                  Text(
                                    'No matching properties found',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: context.primaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : GridView.builder(
                              controller: _gridController,
                              padding: EdgeInsets.fromLTRB(
                                16.w,
                                0,
                                16.w,
                                24.h,
                              ),
                              itemCount: filtered.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                                childAspectRatio: 0.78,
                              ),
                              itemBuilder: (context, idx) {
                                final p = filtered[idx];
                                final isSaved = savedIds.contains(p.id);
                                return FigmaPropertyCard(
                                  imageUrl: p.imageUrls.isNotEmpty
                                      ? p.imageUrls.first
                                      : '',
                                  fallbackIndex: idx,
                                  priceLabel:
                                      CurrencyUtils.formatPrice(p.price),
                                  location:
                                      '${p.areaName ?? p.location}, ${p.city}',
                                  bhkLabel: p.title
                                          .toLowerCase()
                                          .contains('1 rk')
                                      ? '1 RK'
                                      : p.title
                                              .toLowerCase()
                                              .contains('4+ bhk')
                                          ? '4+ BHK'
                                          : p.bedrooms > 0
                                              ? '${p.bedrooms} BHK'
                                              : p.propertyType,
                                  areaLabel: '${p.areaSqFt.toInt()} sq.ft.',
                                  isVerified:
                                      p.isVerified,
                                  isSaved: isSaved,
                                  onTap: () => context
                                      .push('/properties/detail/${p.id}'),
                                  onSaveTap: () {
                                    if (user != null) {
                                      ref
                                          .read(propertyRepositoryProvider)
                                          .toggleSaveProperty(user.uid, p.id);
                                    }
                                  },
                                );
                              },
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

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryOrange : context.cardColor,
          borderRadius: BorderRadius.circular(10.w),
          border: Border.all(
            color: selected
                ? AppTheme.primaryOrange
                : (context.isDarkMode
                    ? context.borderColor
                    : const Color(0xFFEAE4DE)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12.sp,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
            color: selected ? Colors.white : context.primaryTextColor,
          ),
        ),
      ),
    );
  }
}

class _FilterSwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FilterSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12.5.sp,
            color: context.primaryTextColor,
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: AppTheme.primaryOrange,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
