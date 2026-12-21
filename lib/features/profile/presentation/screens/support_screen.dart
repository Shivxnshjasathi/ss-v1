import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int _expandedFaq = 0;

  static const _topics = [
    _HelpTopic(LucideIcons.house, 'Buying & renting'),
    _HelpTopic(LucideIcons.shieldCheck, 'Posting & verification'),
    _HelpTopic(LucideIcons.package, 'Material orders & returns'),
    _HelpTopic(LucideIcons.scale, 'Legal & valuation'),
    _HelpTopic(LucideIcons.landmark, 'Home loan'),
    _HelpTopic(LucideIcons.wrench, 'Home services'),
  ];

  static const _faqs = [
    _FaqItem(
      'How do I verify my property?',
      'Upload ownership papers and RERA details during listing submission. Our verification team completes checks within 24–48 hours.',
    ),
    _FaqItem(
      'What is covered under zero brokerage?',
      'All owner-verified listings let you connect directly with property owners with zero commission or hidden platform fees.',
    ),
    _FaqItem(
      'How long does a legal title search take?',
      'Standard 30-year legal title search and valuation reports are delivered digitally within 3 to 5 business days.',
    ),
    _FaqItem(
      'Can I reschedule a site visit or mover booking?',
      'Yes, open Bookings & Orders in your profile or visit Tracking Hub to reschedule up to 4 hours before the slot.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: 'Help & Support',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 28.h),
              children: [
                // 3 Exact Figma Quick Contact Cards
                Row(
                  children: [
                    Expanded(
                      child: _ContactCard(
                        title: 'Chat with us',
                        icon: Image.asset(
                          FigmaAssets.icChatSupport,
                          width: 24.w,
                          height: 24.w,
                          fit: BoxFit.contain,
                        ),
                        onTap: () => context.push('/chats'),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _ContactCard(
                        title: 'Call support',
                        icon: Icon(
                          LucideIcons.phoneCall,
                          size: 22.w,
                          color: AppTheme.primaryOrange,
                        ),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Support helpline: +91 1800-123-4567',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _ContactCard(
                        title: 'WhatsApp',
                        icon: Image.asset(
                          FigmaAssets.icWhatsapp,
                          width: 24.w,
                          height: 24.w,
                          fit: BoxFit.contain,
                        ),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'WhatsApp Support: +91 98765 43210',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 22.h),
                Text(
                  'Help topics',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w700,
                    color: context.primaryTextColor,
                  ),
                ),
                SizedBox(height: 12.h),
                ..._topics.map(
                  (t) => GestureDetector(
                    onTap: () => context.push('/services/tracking'),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 11.h,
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
                            width: 34.w,
                            height: 34.w,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : const Color(0xFFF4F2F0),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              t.icon,
                              size: 16.w,
                              color: context.primaryTextColor,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              t.label,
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
                  ),
                ),

                SizedBox(height: 16.h),
                Text(
                  'Popular questions',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w700,
                    color: context.primaryTextColor,
                  ),
                ),
                SizedBox(height: 12.h),
                ...List.generate(_faqs.length, (i) {
                  final faq = _faqs[i];
                  final expanded = _expandedFaq == i;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _expandedFaq = expanded ? -1 : i),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.all(14.w),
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
                          Row(
                            children: [
                              Container(
                                width: 22.w,
                                height: 22.w,
                                decoration: const BoxDecoration(
                                  color: AppTheme.softPeach,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  expanded ? Icons.remove : Icons.add,
                                  size: 14.w,
                                  color: AppTheme.primaryOrange,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  faq.question,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: context.primaryTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (expanded) ...[
                            SizedBox(height: 8.h),
                            Padding(
                              padding: EdgeInsets.only(left: 32.w),
                              child: Text(
                                faq.answer,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11.5.sp,
                                  color: context.secondaryTextColor,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final String title;
  final Widget icon;
  final VoidCallback onTap;

  const _ContactCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 6.w),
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
            icon,
            SizedBox(height: 8.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w500,
                color: context.primaryTextColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpTopic {
  final IconData icon;
  final String label;
  const _HelpTopic(this.icon, this.label);
}

class _FaqItem {
  final String question;
  final String answer;
  const _FaqItem(this.question, this.answer);
}
