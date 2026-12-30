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
import '../../data/sample_data.dart';
import 'prepare_quote_screen.dart';
import 'store_view_model.dart';

/// A print request, as the store sees it.
class IncomingJobScreen extends StatelessWidget {
  const IncomingJobScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final job = context.watch<StoreViewModel>().job;
    if (job == null) {
      return const ScreenLayout(
        title: 'طلبات المكتبة',
        children: [SizedBox(height: 80), Center(child: CircularProgressIndicator())],
      );
    }
    return ScreenLayout(
      title: 'طلبات المكتبة',
      footer: [
        PrimaryButton(
          'تجهيز عرض سعر',
          icon: AppIcons.receiptText,
          onPressed: () => AppNavigator.push<void>(context, const PrepareQuoteScreen()),
        ),
        const FooterHint('تفاصيل الطلب ظاهرة للمكتبة فقط'),
      ],
      children: [
        const ListingSummary(
          image: AppImages.printing,
          title: 'مكتبة قَلَم',
          subtitle: 'الرمال، غزة',
          size: 68,
        ),
        const Divider(height: 34, color: AppColors.border),
        Row(
          children: [
            Expanded(child: Text('طلب طباعة', style: AppText.title.copyWith(fontSize: 18))),
            const StatusPill('بانتظار ردّك', tone: PillTone.warning),
          ],
        ),
        const SizedBox(height: 16),
        AppCard.muted(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconTile(AppIcons.userRound),
                  const SizedBox(width: 12),
                  Expanded(child: Text(job.customer, style: AppText.label)),
                  Text(ArabicFormat.stamp(job.receivedAt), style: AppText.small),
                ],
              ),
              const SizedBox(height: 10),
              Text(job.message, style: AppText.body.copyWith(fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Row(
            children: [
              const IconTile(AppIcons.fileText),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.file.name, style: AppText.label),
                    Text(
                      '${ArabicFormat.pages(job.file.pages)}  ·  ${job.file.kind}',
                      style: AppText.small,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TotalStrip(
          label:
              '${ArabicFormat.pages(job.file.pages)} × ${ArabicFormat.money(job.pricePerPage)}',
          value: ArabicFormat.money(job.total),
        ),
      ],
    );
  }
}
