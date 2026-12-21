import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:sampatti_bazar/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';
import 'package:sampatti_bazar/features/properties/domain/property_model.dart';

class PropertyManagementScreen extends ConsumerStatefulWidget {
  final String propertyId;
  const PropertyManagementScreen({super.key, required this.propertyId});

  @override
  ConsumerState<PropertyManagementScreen> createState() => _PropertyManagementScreenState();
}

class _PropertyManagementScreenState extends ConsumerState<PropertyManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, bool> _uploadingStates = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _pickAndUpload(String category) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() => _uploadingStates[category] = true);
        
        final file = File(result.files.single.path!);
        final fileName = '${category.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.${result.files.single.extension}';
        final downloadUrl = await ref.read(storageServiceProvider).upload(
          file,
          StorageService.propertyVaultPath(widget.propertyId, fileName),
        );
        
        final property = await ref.read(propertyRepositoryProvider).getProperty(widget.propertyId);
        if (property != null) {
          final updatedDocs = Map<String, String>.from(property.vaultDocuments ?? {});
          updatedDocs[category] = downloadUrl;
          await ref.read(propertyRepositoryProvider).updatePropertyDocuments(widget.propertyId, updatedDocs);
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ $category uploaded successfully!'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Upload failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _uploadingStates[category] = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final propertyAsync = ref.watch(propertyProvider(widget.propertyId));

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      appBar: AppBar(
        backgroundColor: context.scaffoldColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(LucideIcons.chevronLeft, color: context.iconColor),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Manage Property',
          style: TextStyle(fontWeight: FontWeight.w900, color: context.primaryTextColor, fontSize: 18.sp),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryBlue,
          labelColor: AppTheme.primaryBlue,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Digital Vault', icon: Icon(LucideIcons.shieldCheck)),
            Tab(text: 'Maintenance', icon: Icon(LucideIcons.calendarDays)),
            Tab(text: 'Offers', icon: Icon(LucideIcons.tags)),
          ],
        ),
      ),
      body: propertyAsync.when(
        data: (property) {
          if (property == null) return const Center(child: Text('Property not found'));
          return TabBarView(
            controller: _tabController,
            children: [
              _buildDigitalVault(context, property),
              _buildMaintenanceScheduler(context),
              _buildOffersSection(context, property),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildDigitalVault(BuildContext context, PropertyModel property) {
    return ListView(
      padding: EdgeInsets.all(20.w),
      children: [
        _buildInfoCard(
          'Encrypted Document Vault',
          'Your documents are stored with end-to-end encryption and are only accessible by you.',
          LucideIcons.lock,
          Colors.green,
        ),
        SizedBox(height: 24.h),
        Text('PROPERTY DOCUMENTS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.sp, letterSpacing: 1.2, color: Colors.grey)),
        SizedBox(height: 16.h),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16.w,
          crossAxisSpacing: 16.w,
          childAspectRatio: 1.1,
          children: [
            _buildVaultItem('Property Deed', LucideIcons.fileText, property.vaultDocuments?['Property Deed']),
            _buildVaultItem('Tax Receipts', LucideIcons.receipt, property.vaultDocuments?['Tax Receipts']),
            _buildVaultItem('Insurance', LucideIcons.shield, property.vaultDocuments?['Insurance']),
            _buildVaultItem('Floor Plans', LucideIcons.map, property.vaultDocuments?['Floor Plans']),
          ],
        ),
        SizedBox(height: 32.h),
        ElevatedButton.icon(
          onPressed: () => _pickAndUpload('Other Document'),
          icon: Icon(LucideIcons.upload, size: 18.sp),
          label: Text('UPLOAD NEW DOCUMENT', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.sp)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.w)),
          ),
        ),
      ],
    );
  }

  Widget _buildVaultItem(String title, IconData icon, String? url) {
    final bool isUploaded = url != null;
    final bool isUploading = _uploadingStates[title] ?? false;

    return GestureDetector(
      onTap: isUploading ? null : () => _pickAndUpload(title),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(20.w),
          border: Border.all(color: (isUploaded || isUploading) ? AppTheme.primaryBlue.withValues(alpha: 0.3) : context.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isUploading)
              SizedBox(height: 24.sp, width: 24.sp, child: const CircularProgressIndicator(strokeWidth: 2))
            else
              Icon(icon, color: isUploaded ? AppTheme.primaryBlue : Colors.grey, size: 24.sp),
            const Spacer(),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp)),
            SizedBox(height: 4.h),
            Text(isUploading ? 'Uploading...' : (isUploaded ? 'Uploaded' : 'Tap to upload'), 
                 style: TextStyle(fontSize: 11.sp, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceScheduler(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(20.w),
      children: [
        Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFFFFF8F1), Colors.orange.withValues(alpha: 0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24.sp),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.sparkles, color: Colors.orange, size: 32.sp),
              ),
              SizedBox(width: 20.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Maintenance',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 20.sp,
                        color: Colors.orange[800],
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'We notify you when it\'s time for routine checks to keep your property value high.',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.orange[800]?.withValues(alpha: 0.8),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        _buildMaintenanceItem(
          'AC Servicing',
          'Next due: 15 June 2024',
          LucideIcons.snowflake,
          'OVERDUE',
          Colors.red,
          onTap: () => context.push('/services/other?category=AC Servicing'),
        ),
        _buildMaintenanceItem(
          'Water Tank Cleaning',
          'Next due: 22 July 2024',
          LucideIcons.droplets,
          'UPCOMING',
          Colors.blue,
          onTap: () => context.push('/services/other?category=Water Tank Cleaning'),
        ),
        _buildMaintenanceItem(
          'Pest Control',
          'Last done: 12 April 2024',
          LucideIcons.bug,
          'COMPLETED',
          Colors.green,
          onTap: () => context.push('/services/other?category=House cleaning'),
        ),
        SizedBox(height: 32.h),
        Text(
          'QUICK ACTIONS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 11.sp,
            letterSpacing: 1.2,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: _buildQuickAction(
                'Book Cleaning',
                LucideIcons.brush,
                onTap: () => context.push('/services/other?category=House cleaning'),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: _buildQuickAction(
                'Call Plumber',
                LucideIcons.wrench,
                onTap: () => context.push('/services/other?category=Plumbing services'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMaintenanceItem(
    String title,
    String subtitle,
    IconData icon,
    String status,
    Color statusColor, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(20.w),
          border: Border.all(color: context.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14.w),
              ),
              child: Icon(icon, color: statusColor, size: 20.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.sp,
                      color: context.primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(8.w),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(20.w),
          border: Border.all(color: context.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryBlue, size: 24.sp),
            SizedBox(height: 12.h),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.sp,
                color: context.primaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String desc, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20.w),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32.sp),
          SizedBox(width: 20.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16.sp, color: color)),
                SizedBox(height: 4.h),
                Text(desc, style: TextStyle(fontSize: 12.sp, color: color.withValues(alpha: 0.8), height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOffersSection(BuildContext context, PropertyModel property) {
    final discountController = TextEditingController(text: property.discountedPrice?.toString() ?? '');
    DateTime? selectedExpiry = property.offerExpiry;

    return StatefulBuilder(
      builder: (context, setState) {
        return ListView(
          padding: EdgeInsets.all(20.w),
      children: [
        _buildInfoCard(
          'Special Offers & Discounts',
          'Add a discounted price to feature your property on the Offers screen and attract more buyers.',
          LucideIcons.tags,
          AppTheme.primaryBlue,
        ),
        SizedBox(height: 32.h),
        Text('CURRENT PRICE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.sp, letterSpacing: 1.2, color: Colors.grey)),
        SizedBox(height: 8.h),
        Text('₹${property.price}', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24.sp, color: context.primaryTextColor)),
        
        SizedBox(height: 24.h),
        Text('DISCOUNTED PRICE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.sp, letterSpacing: 1.2, color: Colors.grey)),
        SizedBox(height: 8.h),
        TextField(
          controller: discountController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter new discounted price',
            prefixText: '₹ ',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.w)),
          ),
        ),
        SizedBox(height: 24.h),
        Text('OFFER EXPIRY (OPTIONAL)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.sp, letterSpacing: 1.2, color: Colors.grey)),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: selectedExpiry ?? DateTime.now().add(const Duration(days: 7)),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              setState(() => selectedExpiry = date);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(12.w),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedExpiry != null 
                    ? '${selectedExpiry!.day}/${selectedExpiry!.month}/${selectedExpiry!.year}' 
                    : 'Select Expiry Date',
                  style: TextStyle(fontSize: 14.sp, color: selectedExpiry != null ? context.primaryTextColor : Colors.grey),
                ),
                Icon(LucideIcons.calendarDays, color: Colors.grey, size: 20.sp),
              ],
            ),
          ),
        ),
        if (selectedExpiry != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => selectedExpiry = null),
              child: Text('Clear Date', style: TextStyle(color: Colors.red, fontSize: 12.sp)),
            ),
          ),
        SizedBox(height: 32.h),
        ElevatedButton(
          onPressed: () async {
            final newPrice = double.tryParse(discountController.text.trim());
            if (newPrice != null && newPrice < property.price) {
              await ref.read(propertyRepositoryProvider).updatePropertyDiscount(property.id, newPrice, offerExpiry: selectedExpiry);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Offer applied successfully!'), backgroundColor: Colors.green),
                );
              }
            } else if (discountController.text.trim().isEmpty) {
              await ref.read(propertyRepositoryProvider).updatePropertyDiscount(property.id, null, offerExpiry: null);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Offer removed!'), backgroundColor: Colors.orange),
                );
              }
            } else {
               if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid discounted price!'), backgroundColor: Colors.red),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.w)),
          ),
          child: Text('SAVE OFFER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14.sp)),
        ),
      ],
    );
      },
    );
  }
}
