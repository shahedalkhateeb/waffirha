import 'package:flutter/material.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';

/// Preview only: no payment is connected.
class BoostScreen extends StatelessWidget {
  const BoostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenLayout(
      title: 'ترويج الإعلان',
      footer: [
        PrimaryButton(
          'العودة لإعلاناتي',
          icon: AppIcons.store,
          onPressed: () => Navigator.of(context).pop(),
        ),
        const FooterHint('النشر العادي مجاني عند الإطلاق'),
      ],
      children: [
        const SizedBox(height: 20),
        const RingBadge.primary(AppIcons.megaphone),
        const SizedBox(height: 26),
        Text('خلّي إعلانك يبان أكثر', textAlign: TextAlign.center, style: AppText.display.copyWith(fontSize: 22)),
        const SizedBox(height: 8),
        Text(
          'بنظهر الإعلان بمكان أوضح ضمن فئته.',
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 28),
        const AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  children: [
                    InfoRow('المدة', '٧ أيام'),
                    InfoRow('التجديد', 'بدون تجديد تلقائي'),
                  ],
                ),
              ),
              TotalStrip(label: 'التكلفة', value: '٥ شواكل', radius: BorderRadius.zero),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const NoticeCard(
          icon: AppIcons.info,
          title: 'معاينة فقط',
          text: 'ما رح ينخصم منك أي مبلغ في المعاينة.',
        ),
      ],
    );
  }
}
