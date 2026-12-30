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
import '../../domain/entities/listing.dart';
import 'deal_copy.dart';
import 'deals_view_model.dart';

/// Final confirmation, for direct acceptance and for negotiated terms.
class AgreementScreen extends StatelessWidget {
  const AgreementScreen({super.key, required this.dealId});

  final String dealId;

  @override
  Widget build(BuildContext context) {
    final deal = context.select((DealsViewModel vm) => vm.byId(dealId));
    final copy = DealCopy(deal);
    final price = ArabicFormat.money(deal.finalTerms!.price);

    return ScreenLayout(
      title: copy.agreedHeader,
      showBack: false,
      footer: [
        PrimaryButton(
          'العودة للرئيسية',
          icon: AppIcons.house,
          onPressed: () => AppNavigator.backToHome(context),
        ),
      ],
      children: [
        const SizedBox(height: 8),
        RingBadge(copy.agreedIcon),
        const SizedBox(height: 24),
        Text(copy.agreedTitle, textAlign: TextAlign.center, style: AppText.title),
        const SizedBox(height: 8),
        Text(
          deal.isRevised ? 'وافق صاحب الإعلان على عرضك.' : copy.agreedSubtitle,
          textAlign: TextAlign.center,
          style: AppText.small.copyWith(
            fontSize: 13,
            color: deal.isRevised ? AppColors.success : null,
          ),
        ),
        const SizedBox(height: 28),
        if (deal.isRevised)
          _RevisedTerms(price: price, slot: copy.slot(deal.finalTerms!))
        else
          _AgreedSlot(copy: copy),
        const SizedBox(height: 16),
        AppCard.muted(
          child: Column(
            children: [
              for (final fact in copy.agreedFacts)
                InfoRow(
                  fact.label,
                  fact.value,
                  valueColor: fact.value == 'مشمولة' ? AppColors.success : null,
                ),
              if (!deal.isRevised) ...[
                const Divider(color: AppColors.border),
                InfoRow(copy.agreedTotalLabel, price, valueColor: AppColors.primary),
              ],
            ],
          ),
        ),
        if (deal.isRevised) ...[
          const SizedBox(height: 24),
          Text(copy.revisedHint, textAlign: TextAlign.center, style: AppText.small),
        ],
      ],
    );
  }
}

class _AgreedSlot extends StatelessWidget {
  const _AgreedSlot({required this.copy});

  final DealCopy copy;

  @override
  Widget build(BuildContext context) {
    final detail = copy.agreedSlotDetail;
    return AppCard.soft(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                copy.flow == DealFlow.venue ? AppIcons.calendarDays : AppIcons.clock,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(copy.agreedSlotLabel, style: AppText.label.copyWith(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(copy.agreedSlot, style: AppText.price),
          if (detail != null) Text(detail, style: AppText.small),
        ],
      ),
    );
  }
}

class _RevisedTerms extends StatelessWidget {
  const _RevisedTerms({required this.price, required this.slot});

  final String price;
  final String slot;

  @override
  Widget build(BuildContext context) {
    return AppCard.soft(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('السعر المتفق عليه', style: AppText.smallBold),
                const SizedBox(height: 8),
                Text(price, style: AppText.price.copyWith(fontSize: 20)),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('الموعد', style: AppText.smallBold),
                const SizedBox(height: 10),
                Text(slot, textAlign: TextAlign.end, style: AppText.label.copyWith(color: AppColors.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
