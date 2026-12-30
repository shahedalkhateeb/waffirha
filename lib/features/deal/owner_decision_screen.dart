import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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

/// The owner's view of a counter offer.
class OwnerDecisionScreen extends StatelessWidget {
  const OwnerDecisionScreen({super.key, required this.dealId});

  final String dealId;

  @override
  Widget build(BuildContext context) {
    final deals = context.watch<DealsViewModel>();
    final deal = deals.byId(dealId);
    final copy = DealCopy(deal);
    final counter = deal.counter;
    final offer = deal.offer!;

    return ScreenLayout(
      title: 'عرض وارد',
      footer: [
        if (deal.status == DealStatus.countered)
          OfferActions(
            acceptLabel: 'قبول عرض العميل',
            acceptIcon: AppIcons.check,
            editLabel: 'إعادة عرضي السابق',
            isBusy: deals.isBusy,
            onAccept: () => runAndShowResult(context, dealId, deals.acceptCounter),
            onEdit: () => runAndShowResult(context, dealId, deals.restoreOffer),
            onReject: () => runAndShowResult(context, dealId, deals.declineCounter),
          ),
        const FooterHint('بعد الردّ، بتشوف النتيجة من جهة العميل.'),
      ],
      children: [
        Text('حساب المعلن', style: AppText.smallBold.copyWith(color: AppColors.primary)),
        Text(deal.listing.ownerCaption, style: AppText.title.copyWith(fontSize: 18)),
        const SizedBox(height: 16),
        AppCard.muted(
          padding: const EdgeInsets.all(12),
          child: ListingSummary(
            image: deal.listing.image,
            title: deal.listing.fullTitle,
            subtitle: copy.summary,
          ),
        ),
        const SizedBox(height: 16),
        if (counter != null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('عرض العميل', style: AppText.heading)),
                    const StatusPill('بانتظار ردّك', tone: PillTone.warning),
                  ],
                ),
                const SizedBox(height: 10),
                InfoRow(
                  'السعر المقترح',
                  ArabicFormat.money(counter.price),
                  valueColor: AppColors.primary,
                ),
                InfoRow('الموعد', copy.slot(counter)),
                if (counter.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(counter.note, style: AppText.body.copyWith(fontSize: 13)),
                ],
                const Divider(height: 24, color: AppColors.border),
                Row(
                  children: [
                    Text('عرضك السابق', style: AppText.small),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${ArabicFormat.money(offer.price)} • ${copy.slot(offer)}',
                        textAlign: TextAlign.end,
                        style: AppText.smallBold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        Text(
          'بقبولك، بيتثبّت السعر والموعد المقترحان.',
          textAlign: TextAlign.center,
          style: AppText.small,
        ),
      ],
    );
  }
}
