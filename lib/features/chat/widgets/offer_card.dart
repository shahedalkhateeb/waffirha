import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_format.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/surfaces.dart';
import '../../../domain/entities/listing.dart';
import '../../deal/deal_copy.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.copy,
    required this.onAccept,
    required this.onEdit,
    required this.onReject,
    required this.isBusy,
  });

  final DealCopy copy;
  final VoidCallback onAccept;
  final VoidCallback onEdit;
  final VoidCallback onReject;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final price = ArabicFormat.money(copy.deal.offer!.price);
    final totalLabel = copy.offerTotalLabel;
    final file = copy.deal.request?.file;

    return AppCard(
      borderColor: AppColors.primaryBorder,
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconTile(copy.offerIcon),
              const SizedBox(width: 12),
              Expanded(child: Text(copy.offerTitle, style: AppText.title.copyWith(fontSize: 18))),
            ],
          ),
          const SizedBox(height: 10),
          Text(copy.offerIntro, style: AppText.body.copyWith(fontSize: 13)),
          if (file != null)
            Text(
              '${ArabicFormat.pages(file.pages)} × ${DealCopy.price(copy.listing)}',
              style: AppText.small,
            ),
          const Divider(height: 26, color: AppColors.border),
          for (final fact in copy.offerFacts)
            InfoRow(
              fact.label,
              fact.value,
              valueColor: fact.value == price ? AppColors.primary : null,
            ),
          if (copy.flow == DealFlow.venue)
            const _InlineNote(
              icon: AppIcons.circleCheck,
              text: 'الطاولات والكراسي مشمولة',
              color: AppColors.success,
            ),
          if (copy.flow == DealFlow.printing)
            _InlineNote(icon: AppIcons.mapPin, text: copy.listing.meetingPlace),
          if (totalLabel != null) ...[
            const SizedBox(height: 12),
            TotalStrip(label: totalLabel, value: price),
          ],
          const SizedBox(height: 16),
          OfferActions(
            acceptLabel: copy.acceptLabel,
            editLabel: 'طلب تعديل',
            isBusy: isBusy,
            onAccept: onAccept,
            onEdit: onEdit,
            onReject: onReject,
          ),
        ],
      ),
    );
  }
}

class _InlineNote extends StatelessWidget {
  const _InlineNote({required this.icon, required this.text, this.color = AppColors.muted});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: AppText.small.copyWith(color: color))),
      ],
    ),
  );
}
