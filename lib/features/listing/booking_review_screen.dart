import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../../domain/entities/deal.dart';
import '../../domain/entities/listing.dart';
import '../deal/deal_navigation.dart';
import '../deal/deals_view_model.dart';

/// Review the chosen day and write to the venue before sending the request.
class BookingReviewScreen extends StatefulWidget {
  const BookingReviewScreen({super.key, required this.listing, required this.day});

  final Listing listing;
  final DayAvailability day;

  @override
  State<BookingReviewScreen> createState() => _BookingReviewScreenState();
}

class _BookingReviewScreenState extends State<BookingReviewScreen> {
  late final _message = TextEditingController(
    text:
        'مرحبًا، بدي أحجز الصالة يوم ${ArabicFormat.weekday(widget.day.start)} '
        '${ArabicFormat.dayMonth(widget.day.start)}.\nهل الطاولات والكراسي ضمن السعر؟',
  );
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'اكتبي رسالة للصالة قبل الإرسال.');
      return;
    }
    await openWithRequest(
      context,
      widget.listing,
      DealRequest(message: text, start: widget.day.start, end: widget.day.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final day = widget.day;
    final isBusy = context.select((DealsViewModel vm) => vm.isBusy);

    return ScreenLayout(
      title: 'مراجعة الحجز',
      footer: [
        PrimaryButton('إرسال طلب الحجز', icon: AppIcons.send, isLoading: isBusy, onPressed: _send),
        const FooterHint('بعد إرسال الطلب، رح يوصلك رد الصالة بالمحادثة.'),
      ],
      children: [
        AppCard.muted(
          padding: const EdgeInsets.all(12),
          child: ListingSummary(
            image: listing.image,
            title: listing.fullTitle,
            subtitle: listing.ownerSubtitle,
            size: 72,
          ),
        ),
        SectionTitle(
          'تفاصيل المناسبة',
          trailing: LinkButton('تغيير الموعد', onPressed: () => Navigator.of(context).pop()),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  children: [
                    InfoRow('تاريخ الحفل', ArabicFormat.fullDate(day.start)),
                    InfoRow('الوقت', 'من ${ArabicFormat.range(day.start, day.end)}'),
                    const InfoRow('السعة', 'حتى ٣٠٠ ضيف'),
                  ],
                ),
              ),
              TotalStrip(
                label: 'الإجمالي ليوم واحد',
                value: ArabicFormat.money(listing.price),
                radius: BorderRadius.zero,
              ),
            ],
          ),
        ),
        const SectionTitle('رسالتك للصالة'),
        TextField(
          controller: _message,
          minLines: 3,
          maxLines: 6,
          style: AppText.body.copyWith(fontSize: 13),
          decoration: InputDecoration(errorText: _error),
        ),
      ],
    );
  }
}
