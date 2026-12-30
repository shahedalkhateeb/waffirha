import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/config/app_clock.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/app_time_picker.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/sample_data.dart';
import 'quote_sent_screen.dart';
import 'store_view_model.dart';

class PrepareQuoteScreen extends StatelessWidget {
  const PrepareQuoteScreen({super.key});

  Future<void> _changePickup(BuildContext context, DateTime current) async {
    final store = context.read<StoreViewModel>();
    final picked = await pickTime(context, current);
    if (picked == null) return;
    if (picked.isBefore(AppClock.now())) {
      if (context.mounted) showMessage(context, 'اختاري موعدًا بعد الوقت الحالي.');
      return;
    }
    store.changePickup(picked);
  }

  Future<void> _send(BuildContext context) async {
    final sent = await context.read<StoreViewModel>().sendQuote();
    if (!context.mounted) return;
    if (sent) {
      AppNavigator.pushFromRoot(context, const QuoteSentScreen());
    } else {
      showMessage(context, actionFailedMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = context.watch<StoreViewModel>().job!;
    return ScreenLayout(
      title: 'عرض سعر جديد',
      footer: [
        PrimaryButton('إرسال عرض السعر', icon: AppIcons.send, onPressed: () => _send(context)),
        const FooterHint('الاتفاق بيصير بعد قبول العميل للعرض'),
      ],
      children: [
        Text('عرض طباعة إلى ${job.customer}', style: AppText.title.copyWith(fontSize: 18)),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(12),
          onTap: () => Navigator.of(context).pop(),
          child: Row(
            children: [
              Expanded(
                child: ListingSummary(
                  image: AppImages.printing,
                  title: 'طباعة مستندات',
                  subtitle: '${ArabicFormat.pages(job.file.pages)}  ·  ${job.file.name}',
                ),
              ),
              const Icon(AppIcons.chevronLeft, size: 20, color: AppColors.primary),
            ],
          ),
        ),
        const SectionTitle('تفاصيل السعر'),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  children: [
                    const InfoRow('الطباعة', 'ألوان، نسخة واحدة'),
                    InfoRow('سعر الصفحة', ArabicFormat.money(job.pricePerPage)),
                  ],
                ),
              ),
              TotalStrip(
                label: 'الإجمالي',
                value: ArabicFormat.money(job.total),
                radius: BorderRadius.zero,
              ),
            ],
          ),
        ),
        const SectionTitle('موعد الاستلام المقترح'),
        AppCard(
          borderColor: AppColors.primaryBorder,
          onTap: () => _changePickup(context, job.pickupAt),
          child: Row(
            children: [
              const IconTile(AppIcons.clock),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اليوم الساعة ${ArabicFormat.timeLong(job.pickupAt)}',
                      style: AppText.label.copyWith(color: AppColors.primary),
                    ),
                    Text('الاستلام من مكتبة قَلَم، الرمال', style: AppText.small),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
