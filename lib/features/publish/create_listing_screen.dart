import 'package:flutter/material.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../../domain/entities/listing.dart';
import 'listing_form_screen.dart';

class CreateListingScreen extends StatelessWidget {
  const CreateListingScreen({super.key});

  static const _types = [
    (ListingType.service, AppIcons.briefcase, 'خدمة', 'صيانة، طباعة أو تسويق'),
    (ListingType.sale, AppIcons.shoppingBag, 'منتج للبيع', 'منتجات جديدة أو مستعملة'),
    (ListingType.rental, AppIcons.calendarDays, 'إيجار', 'أدوات، معدات أو مساحات'),
  ];

  @override
  Widget build(BuildContext context) {
    return ScreenLayout(
      title: 'إضافة إعلان',
      children: [
        const SizedBox(height: 20),
        Text('شو بدك تعرض؟', style: AppText.display.copyWith(fontSize: 22)),
        Text('حدّد نوع الإعلان وكمّل بياناته قبل النشر.', style: AppText.small),
        const SizedBox(height: 22),
        for (final (type, icon, title, subtitle) in _types)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppCard(
              onTap: () => AppNavigator.push<void>(context, ListingFormScreen(type: type)),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconTile(icon, size: 54),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppText.heading),
                        Text(subtitle, style: AppText.small),
                      ],
                    ),
                  ),
                  const Icon(AppIcons.chevronLeft, size: 20, color: AppColors.primary),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        const NoticeCard(
          icon: AppIcons.circleCheck,
          title: 'النشر مجانًا عند الإطلاق',
          text: 'بتقدر تروّج إعلانك لاحقًا من صفحة إعلاناتي.',
        ),
      ],
    );
  }
}
