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
import '../../domain/entities/deal.dart';
import 'deal_copy.dart';
import 'deal_navigation.dart';
import 'deals_view_model.dart';
import 'owner_decision_screen.dart';

/// Shown after the customer sends a counter offer.
class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key, required this.dealId});

  final String dealId;

  @override
  Widget build(BuildContext context) {
    final deal = context.select((DealsViewModel vm) => vm.byId(dealId));
    final copy = DealCopy(deal);
    final counter = deal.counter;
    final hasReply = deal.status != DealStatus.countered;

    return ScreenLayout(
      title: 'حالة العرض',
      showBack: false,
      footer: [
        if (hasReply)
          PrimaryButton(
            'عرض ردّ صاحب الإعلان',
            icon: AppIcons.mailOpen,
            onPressed: () => AppNavigator.pushFromRoot(context, screenForDeal(deal)),
          )
        else
          // Demo only: both sides run on one device. Remove with real accounts.
          PrimaryButton(
            'التبديل لصاحب الإعلان',
            icon: AppIcons.mailOpen,
            onPressed: () =>
                AppNavigator.push<void>(context, OwnerDecisionScreen(dealId: dealId)),
          ),
        const SizedBox(height: 6),
        LinkButton('العودة للرئيسية', onPressed: () => AppNavigator.backToHome(context)),
      ],
      children: [
        const SizedBox(height: 8),
        const RingBadge.pending(),
        const SizedBox(height: 24),
        Text('بانتظار ردّ صاحب الإعلان', textAlign: TextAlign.center, style: AppText.title),
        const SizedBox(height: 8),
        Text(
          'وصل عرضك إلى ${deal.listing.ownerCaption}.',
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 28),
        if (counter != null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListingSummary(
                  image: deal.listing.image,
                  title: deal.listing.fullTitle,
                  subtitle: copy.summary,
                  size: 50,
                ),
                const Divider(height: 24, color: AppColors.border),
                InfoRow('عرضك', ArabicFormat.money(counter.price), valueColor: AppColors.primary),
                InfoRow('الموعد', copy.slot(counter)),
                if (counter.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(counter.note, style: AppText.small),
                ],
              ],
            ),
          ),
        const SizedBox(height: 28),
        Text('لسّه ما تأكّد الاتفاق.', textAlign: TextAlign.center, style: AppText.small),
      ],
    );
  }
}
