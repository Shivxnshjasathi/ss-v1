import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';
import 'package:sampatti_bazar/core/utils/currency_utils.dart';
import 'package:sampatti_bazar/features/services/domain/marketplace_data.dart';

class OffersScreen extends ConsumerStatefulWidget {
  const OffersScreen({super.key});

  @override
  ConsumerState<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends ConsumerState<OffersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldColor,
      appBar: AppBar(
        backgroundColor: context.scaffoldColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  border: Border.all(color: context.borderColor),
                  borderRadius: BorderRadius.circular(10.w),
                ),
                child: Icon(
                  LucideIcons.arrowLeft,
                  color: context.iconColor,
                  size: 14.sp,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              "Flash Offers",
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: context.primaryTextColor,
                fontSize: 18.sp,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryBlue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.primaryBlue,
          indicatorWeight: 3,
          labelStyle: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.sp, fontFamily: 'Poppins'),
          tabs: const [
            Tab(text: "PROPERTIES"),
            Tab(text: "MARKETPLACE"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFlashSaleList(),
          _buildMarketplaceOfferList(),
        ],
      ),
    );
  }

  Widget _buildFlashSaleList() {
    final propertiesAsync = ref.watch(discountedPropertiesProvider);

    return propertiesAsync.when(
      data: (properties) {
        if (properties.isEmpty) {
          return Center(child: Text('No active property offers right now', style: TextStyle(color: Colors.grey, fontSize: 14.sp)));
        }
        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: properties.length,
          itemBuilder: (context, index) {
            final prop = properties[index];
            return Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: GestureDetector(
                onTap: () => context.push('/properties/detail/${prop.id}'),
                child: _buildFlashSaleCard(
                  prop.title,
                  prop.city,
                  CurrencyUtils.formatPrice(prop.price),
                  prop.activeDiscountedPrice != null ? CurrencyUtils.formatPrice(prop.activeDiscountedPrice!) : '',
                  prop.imageUrls.isNotEmpty ? prop.imageUrls.first : 'https://images.unsplash.com/photo-1568605114967-8130f3a36994?w=400',
                  prop.offerExpiry,
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error loading offers', style: TextStyle(color: Colors.red))),
    );
  }

  Widget _buildMarketplaceOfferList() {
    final discountedProducts = MarketplaceData.products.where((p) => p.activeDiscountedPrice != null).toList();

    if (discountedProducts.isEmpty) {
      return Center(child: Text('No active marketplace offers right now', style: TextStyle(color: Colors.grey, fontSize: 14.sp)));
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: discountedProducts.length,
      itemBuilder: (context, index) {
        final product = discountedProducts[index];
        return Padding(
          padding: EdgeInsets.only(bottom: 16.h),
          child: GestureDetector(
            onTap: () => context.push('/services/marketplace'), // Go to marketplace screen
            child: _buildFlashSaleCard(
              product.name,
              "${product.brand ?? 'Premium'} • ${product.unit}",
              CurrencyUtils.formatPrice(product.price),
              product.activeDiscountedPrice != null ? CurrencyUtils.formatPrice(product.activeDiscountedPrice!) : '',
              product.image,
              product.offerExpiry,
            ),
          ),
        );
      },
    );
  }

  Widget _buildFlashSaleCard(String title, String loc, String oldPrice, String newPrice, String imageUrl, DateTime? expiry) {
    String timerText = 'Limited Time Offer';
    if (expiry != null) {
      final diff = expiry.difference(DateTime.now());
      if (diff.isNegative) {
        timerText = 'Offer Expired';
      } else if (diff.inDays > 0) {
        timerText = 'Expires in ${diff.inDays} days';
      } else if (diff.inHours > 0) {
        timerText = 'Expires in ${diff.inHours} hours';
      } else {
        timerText = 'Expires in ${diff.inMinutes} mins';
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16.w),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 160.h,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.w)),
              image: DecorationImage(
                image: CachedNetworkImageProvider(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 12.h,
                  left: 12.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6.w)),
                    child: Text('SALE LIVE', style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16.sp), maxLines: 1)),
                    if (expiry != null)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6.w)),
                        child: Row(
                          children: [
                            Icon(LucideIcons.clock, size: 10.sp, color: Colors.orange),
                            SizedBox(width: 4.w),
                            Text(timerText, style: TextStyle(fontSize: 10.sp, color: Colors.orange, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )
                  ],
                ),
                SizedBox(height: 4.h),
                Text(loc, style: TextStyle(color: Colors.grey, fontSize: 12.sp), maxLines: 1),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Text(newPrice, style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w900, fontSize: 20.sp)),
                    SizedBox(width: 8.w),
                    Text(oldPrice, style: TextStyle(color: Colors.grey, fontSize: 12.sp, decoration: TextDecoration.lineThrough)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

