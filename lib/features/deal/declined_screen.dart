import 'package:flutter/material.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../shell/shell_view_model.dart';

class DeclinedScreen extends StatelessWidget {
  const DeclinedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenLayout(
      title: 'حالة العرض',
      showBack: false,
      footer: [
        PrimaryButton(
          'تصفّح الإعلانات',
          icon: AppIcons.search,
          onPressed: () => AppNavigator.backToTab(context, AppTab.explore),
        ),
        const SizedBox(height: 6),
        LinkButton('العودة للرئيسية', onPressed: () => AppNavigator.backToHome(context)),
      ],
      children: [
        const SizedBox(height: 56),
        const RingBadge.declined(),
        const SizedBox(height: 28),
        Text('تم رفض العرض', textAlign: TextAlign.center, style: AppText.title),
        const SizedBox(height: 10),
        Text(
          'انتهى التفاوض بدون اتفاق.',
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 44),
        const NoticeCard(
          icon: AppIcons.info,
          title: 'ما ترتّب عليك أي التزام',
          text: 'بتقدر تتصفح الإعلانات وتختار عرضًا آخر.',
        ),
      ],
    );
  }
}
