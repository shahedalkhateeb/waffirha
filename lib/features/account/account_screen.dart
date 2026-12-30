import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../publish/create_listing_screen.dart';
import '../publish/my_listings_screen.dart';
import '../store/incoming_job_screen.dart';
import '../store/quote_sent_screen.dart';
import '../store/store_view_model.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isQuoted = context.select((StoreViewModel vm) => vm.job?.isQuoted ?? false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      children: [
        Text('حسابي', style: AppText.display),
        const SizedBox(height: 14),
        const _ProfileCard(name: 'نسمة', place: 'غزة، الرمال'),
        const SectionTitle('إدارة إعلاناتي'),
        _MenuCard(
          icon: AppIcons.store,
          title: 'إعلاناتي',
          subtitle: 'عرض الإعلانات وخيارات الترويج',
          onTap: () => AppNavigator.push<void>(context, const MyListingsScreen()),
        ),
        const SizedBox(height: 12),
        _MenuCard(
          icon: AppIcons.squarePlus,
          title: 'إضافة إعلان',
          subtitle: 'خدمة أو منتج أو إيجار',
          onTap: () => AppNavigator.push<void>(context, const CreateListingScreen()),
        ),
        const SectionTitle('التبديل لحساب المعلن'),
        _MenuCard(
          icon: AppIcons.inbox,
          title: 'مكتبة قَلَم',
          subtitle: isQuoted ? 'تم إرسال عرض السعر، بانتظار العميل' : 'طلب طباعة جديد بانتظار ردّك',
          isHighlighted: true,
          onTap: () => AppNavigator.push<void>(
            context,
            isQuoted ? const QuoteSentScreen() : const IncomingJobScreen(),
          ),
        ),
        const SizedBox(height: 18),
        Text('رقم جوالك مخفي عن المستخدمين', textAlign: TextAlign.center, style: AppText.small),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.name, required this.place});

  final String name;
  final String place;

  @override
  Widget build(BuildContext context) {
    return AppCard.soft(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 76,
            height: 76,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
            child: Text(
              name.substring(0, 2),
              style: AppText.display.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.title.copyWith(fontSize: 18)),
                Text(place, style: AppText.small),
                const SizedBox(height: 6),
                Text(
                  'بيظهر أول حرفين من اسمك فقط',
                  style: AppText.smallBold.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isHighlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      color: isHighlighted ? AppColors.primarySoft : AppColors.white,
      borderColor: isHighlighted ? AppColors.primarySoft : AppColors.border,
      child: Row(
        children: [
          IconTile(icon, background: isHighlighted ? AppColors.white : AppColors.primarySoft),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.label),
                Text(subtitle, style: AppText.small),
              ],
            ),
          ),
          const Icon(AppIcons.chevronLeft, size: 20, color: AppColors.primary),
        ],
      ),
    );
  }
}
