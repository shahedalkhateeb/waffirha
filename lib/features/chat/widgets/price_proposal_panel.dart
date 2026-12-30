import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_format.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/screen_layout.dart';
import '../../../domain/entities/deal.dart';
import '../../../domain/entities/listing.dart';
import 'bottom_panel.dart';

/// The buyer suggests a price for a product.
class PriceProposalPanel extends StatefulWidget {
  const PriceProposalPanel({
    super.key,
    required this.listing,
    required this.onSend,
    required this.isBusy,
  });

  final Listing listing;
  final ValueChanged<DealRequest> onSend;
  final bool isBusy;

  @override
  State<PriceProposalPanel> createState() => _PriceProposalPanelState();
}

class _PriceProposalPanelState extends State<PriceProposalPanel> {
  late final _price = TextEditingController(text: ArabicFormat.number(widget.listing.price - 30));
  String? _error;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _send() {
    final price = ArabicFormat.parseNumber(_price.text);
    if (price == null || price <= 0 || price > widget.listing.price) {
      setState(() => _error = 'اكتبي سعرًا بين ١ و${ArabicFormat.number(widget.listing.price)} شيكل.');
      return;
    }
    widget.onSend(
      DealRequest(
        message: 'بناسبك ${ArabicFormat.money(price)} إذا استلمته اليوم؟',
        proposedPrice: price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomPanel(
      children: [
        Text('اقتراح سعر', style: AppText.heading),
        Text('سعر الإعلان ${ArabicFormat.money(widget.listing.price)}', style: AppText.small),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(child: Text('عرضك للبائع', style: AppText.label)),
              SizedBox(
                width: 90,
                child: TextField(
                  controller: _price,
                  textAlign: TextAlign.end,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
                    LengthLimitingTextInputFormatter(7),
                  ],
                  style: AppText.price,
                  decoration: const InputDecoration(
                    filled: false,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  ),
                ),
              ),
              Text('شيكل', style: AppText.price),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_error!, style: AppText.small.copyWith(color: AppColors.danger)),
          ),
        const SizedBox(height: 14),
        PrimaryButton('إرسال الاقتراح', icon: AppIcons.send, isLoading: widget.isBusy, onPressed: _send),
        const FooterHint('بإمكانك مراجعة رد البائع قبل الاتفاق.'),
      ],
    );
  }
}
