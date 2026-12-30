import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/surfaces.dart';
import '../../domain/entities/deal.dart';
import '../deal/deal_copy.dart';
import '../deal/deal_navigation.dart';
import '../deal/deals_view_model.dart';
import '../shell/shell_view_model.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deals = context.watch<DealsViewModel>().conversations;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      children: [
        Text('الرسائل', style: AppText.display),
        Text('محادثاتي مع أصحاب الإعلانات', style: AppText.small),
        const SizedBox(height: 16),
        if (deals.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                const IconTile(AppIcons.messagesSquare, size: 60),
                const SizedBox(height: 14),
                Text('لسّه ما عندك محادثات', style: AppText.heading),
                Text('راسلي صاحب أي إعلان وبتظهر المحادثة هون.', style: AppText.small),
                const SizedBox(height: 8),
                LinkButton(
                  'تصفّح الإعلانات',
                  onPressed: () => context.read<ShellViewModel>().select(AppTab.explore),
                ),
              ],
            ),
          )
        else
          for (final deal in deals) _ConversationTile(deal),
        const SizedBox(height: 24),
        const NoticeCard(icon: AppIcons.shieldCheck, title: 'رقم جوالك مخفي داخل المحادثات.'),
      ],
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile(this.deal);

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final copy = DealCopy(deal);
    return InkWell(
      onTap: () => AppNavigator.push<void>(context, screenForDeal(deal)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            AppImage(deal.listing.image, width: 64, height: 64, radius: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(copy.conversationTitle, style: AppText.label.copyWith(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                    copy.conversationPreview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: deal.isUnread
                        ? AppText.smallBold.copyWith(color: AppColors.primary)
                        : AppText.small,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                Text(ArabicFormat.stamp(deal.updatedAt), style: AppText.small.copyWith(fontSize: 11)),
                const SizedBox(height: 10),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: deal.isUnread ? AppColors.primary : Colors.transparent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
