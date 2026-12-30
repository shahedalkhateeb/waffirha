import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../shell/shell_view_model.dart';
import 'store_view_model.dart';

class QuoteSentScreen extends StatelessWidget {
  const QuoteSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final job = context.watch<StoreViewModel>().job!;
    return ScreenLayout(
      title: 'حالة العرض',
      showBack: false,
      footer: [
        PrimaryButton(
          'العودة لحسابي',
          icon: AppIcons.circleUserRound,
          onPressed: () => AppNavigator.backToTab(context, AppTab.account),
        ),
      ],
      children: [
        const SizedBox(height: 8),
        const RingBadge(AppIcons.send),
        const SizedBox(height: 24),
        Text('تم إرسال عرض السعر', textAlign: TextAlign.center, style: AppText.title),
        const SizedBox(height: 8),
        Text(
          'بانتظار ردّ العميل على السعر وموعد الاستلام',
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 28),
        AppCard.muted(
          child: Column(
            children: [
              InfoRow('الملف', job.file.name),
              InfoRow('الطباعة', '${ArabicFormat.pages(job.file.pages)} ملوّنة'),
              InfoRow('الاستلام', 'اليوم ${ArabicFormat.time(job.pickupAt)}'),
              const Divider(color: AppColors.border),
              InfoRow('المجموع', ArabicFormat.money(job.total), valueColor: AppColors.primary),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.warningSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(AppIcons.clock, size: 20, color: AppColors.warning),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'تبدأ الطباعة بعد قبول العميل للعرض.',
                  style: AppText.smallBold.copyWith(color: AppColors.warning),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
