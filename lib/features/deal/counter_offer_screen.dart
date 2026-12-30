import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_clock.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/app_time_picker.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../../domain/entities/deal.dart';
import 'deal_copy.dart';
import 'deal_navigation.dart';
import 'deals_view_model.dart';

/// The customer proposes another price or time.
class CounterOfferScreen extends StatefulWidget {
  const CounterOfferScreen({super.key, required this.dealId});

  final String dealId;

  @override
  State<CounterOfferScreen> createState() => _CounterOfferScreenState();
}

class _CounterOfferScreenState extends State<CounterOfferScreen> {
  late final Offer _offer = context.read<DealsViewModel>().byId(widget.dealId).offer!;
  late final _price = TextEditingController(text: ArabicFormat.number(_offer.price));
  final _note = TextEditingController();
  late DateTime _start = _offer.start;
  String? _error;

  @override
  void dispose() {
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await pickTime(context, _start);
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _send() async {
    final price = ArabicFormat.parseNumber(_price.text);
    final String? error;
    if (price == null || price <= 0) {
      error = 'اكتبي سعرًا صحيحًا.';
    } else if (_start.isBefore(AppClock.now())) {
      error = 'اختاري موعدًا بعد الوقت الحالي.';
    } else if (price == _offer.price && _start == _offer.start) {
      error = 'غيّري السعر أو الموعد قبل الإرسال.';
    } else {
      error = null;
    }
    setState(() => _error = error);
    if (error != null) return;

    final deals = context.read<DealsViewModel>();
    final copy = DealCopy(deals.byId(widget.dealId));
    final counter = Offer(
      price: price!,
      start: _start,
      end: copy.endFor(_start),
      note: _note.text.trim(),
    );
    await runAndShowResult(context, widget.dealId, (id) => deals.sendCounter(id, counter));
  }

  @override
  Widget build(BuildContext context) {
    final deals = context.watch<DealsViewModel>();
    final deal = deals.byId(widget.dealId);
    final copy = DealCopy(deal);

    return ScreenLayout(
      title: 'قدّم عرضك',
      footer: [
        PrimaryButton(
          'إرسال عرضي',
          icon: AppIcons.send,
          isLoading: deals.isBusy,
          onPressed: _send,
        ),
        const SizedBox(height: 6),
        LinkButton('رجوع بدون إرسال', onPressed: () => Navigator.of(context).pop()),
      ],
      children: [
        AppCard.muted(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              ListingSummary(
                image: deal.listing.image,
                title: deal.listing.fullTitle,
                subtitle: copy.summary,
              ),
              const Divider(height: 22, color: AppColors.border),
              Row(
                children: [
                  Text('العرض الحالي', style: AppText.small),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${ArabicFormat.money(_offer.price)}  •  ${copy.slot(_offer)}',
                      textAlign: TextAlign.end,
                      style: AppText.smallBold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text('شو بناسبك؟', style: AppText.title.copyWith(fontSize: 18)),
        Text('اقترح سعرًا أو موعدًا مختلفًا.', style: AppText.small),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Field(
                label: 'عرضك بالشيكل',
                child: TextField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
                    LengthLimitingTextInputFormatter(7),
                  ],
                  style: AppText.price,
                  decoration: InputDecoration(
                    fillColor: AppColors.primarySoft,
                    suffixIcon: const Icon(AppIcons.pencil, size: 18, color: AppColors.primary),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primaryBorder),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Field(
                label: copy.counterTimeLabel(_offer),
                child: AppCard(
                  onTap: _pickTime,
                  radius: 12,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: SizedBox(
                    height: 51,
                    child: Row(
                      children: [
                        Expanded(child: Text(ArabicFormat.time(_start), style: AppText.label)),
                        const Icon(AppIcons.clock, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: AppText.small.copyWith(color: AppColors.danger)),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text('رسالة لصاحب الإعلان', style: AppText.label.copyWith(fontSize: 13)),
            ),
            Text('اختياري', style: AppText.small),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _note,
          minLines: 3,
          maxLines: 5,
          maxLength: 300,
          buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
          style: AppText.body.copyWith(fontSize: 13),
          decoration: InputDecoration(hintText: copy.counterNoteHint),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const IconTile(
              AppIcons.clock,
              size: 36,
              background: AppColors.warningSoft,
              color: AppColors.warning,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text('الاتفاق بيصير بعد موافقة الطرف الثاني.', style: AppText.small),
            ),
          ],
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: AppText.smallBold),
      const SizedBox(height: 8),
      child,
    ],
  );
}
