import 'package:flutter/material.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../../domain/entities/deal.dart';
import '../../domain/entities/listing.dart';
import '../deal/deal_copy.dart';
import '../deal/deal_navigation.dart';
import '../publish/my_listings_screen.dart';
import 'booking_review_screen.dart';

class ListingDetailsScreen extends StatelessWidget {
  const ListingDetailsScreen({super.key, required this.listing});

  final Listing listing;

  static const _factIcons = {
    FactKind.place: AppIcons.mapPin,
    FactKind.hours: AppIcons.clock,
    FactKind.print: AppIcons.printer,
    FactKind.pickup: AppIcons.store,
    FactKind.capacity: AppIcons.users,
    FactKind.storage: AppIcons.smartphone,
    FactKind.battery: AppIcons.batteryFull,
    FactKind.condition: AppIcons.circleCheck,
    FactKind.contents: AppIcons.package,
    FactKind.returns: AppIcons.rotateCcw,
  };

  @override
  Widget build(BuildContext context) {
    final status = listing.statusLabel;
    return ScreenLayout(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      footer: _footer(context),
      children: [
        _Cover(listing: listing),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(listing.fullTitle, style: AppText.display.copyWith(fontSize: 22)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: Text(DealCopy.price(listing), style: AppText.price)),
                  if (status != null) StatusPill(status, tone: PillTone.success, minWidth: 96),
                ],
              ),
              const SizedBox(height: 16),
              for (final fact in listing.facts) _FactRow(_factIcons[fact.kind]!, fact.text),
              if (listing.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(listing.description, style: AppText.body),
              ],
              const SizedBox(height: 14),
              ?_extra(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget? _extra(BuildContext context) => switch (listing.flow) {
    DealFlow.printing => const NoticeCard(
      icon: AppIcons.paperclip,
      title: 'بحاجة لطباعة ملف؟',
      text: 'أرفقي الملف واسألي عن التكلفة وموعد الاستلام.',
    ),
    DealFlow.purchase => const NoticeCard(
      icon: AppIcons.shieldCheck,
      title: 'افحصي الهاتف قبل الشراء',
      text: 'اتّفقي مع البائع على مكان عام للفحص والاستلام.',
    ),
    DealFlow.venue => _DayPicker(listing: listing),
    DealFlow.toolRental => _RentalPeriod(day: listing.availability.first),
    null => null,
  };

  List<Widget> _footer(BuildContext context) => switch (listing.flow) {
    DealFlow.printing => [
      PrimaryButton(
        'مراسلة صاحب الإعلان',
        icon: AppIcons.messageCircle,
        onPressed: () => openConversation(context, listing),
      ),
      const FooterHint('المراسلة مجانية داخل وفّرها'),
    ],
    DealFlow.purchase => [
      PrimaryButton(
        'مراسلة البائع',
        icon: AppIcons.messageCircle,
        onPressed: () => openConversation(context, listing),
      ),
      const FooterHint('رقمك مخفي أثناء المحادثة'),
    ],
    DealFlow.venue => const [FooterHint('اختاري يومًا متاحًا لمراجعة تفاصيل الحجز')],
    DealFlow.toolRental => [
      PrimaryButton(
        'طلب استئجار ليوم واحد',
        icon: AppIcons.calendarDays,
        onPressed: () {
          final day = listing.availability.first;
          openWithRequest(
            context,
            listing,
            DealRequest(
              message:
                  'بدي الدريل ليوم واحد من صباح ${ArabicFormat.weekday(day.start)}. '
                  'البطارية والشاحن ضمن السعر؟',
              start: day.start,
              end: day.end,
            ),
          );
        },
      ),
      const FooterHint('راجعي عرض المالك قبل تأكيد الإيجار'),
    ],
    null => [
      PrimaryButton(
        'إدارة إعلاناتي',
        icon: AppIcons.store,
        onPressed: () => AppNavigator.push<void>(context, const MyListingsScreen()),
      ),
      const FooterHint('هذا إعلانك، وهيك بيظهر للناس'),
    ],
  };
}

class _Cover extends StatelessWidget {
  const _Cover({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AspectRatio(aspectRatio: 1.47, child: AppImage(listing.image, radius: 22)),
        PositionedDirectional(
          top: 12,
          start: 12,
          child: RoundIconButton.back(
            background: AppColors.white,
            isCircle: true,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        PositionedDirectional(
          top: 20,
          end: 14,
          child: StatusPill(listing.type.badge, tone: PillTone.white),
        ),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Icon(icon, size: 21, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: AppText.body.copyWith(fontSize: 13.5, height: 1.5))),
      ],
    ),
  );
}

class _DayPicker extends StatelessWidget {
  const _DayPicker({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final first = listing.availability.first.start;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(color: AppColors.border),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: Text('اختاري يوم الحفل', style: AppText.heading)),
            Text(
              '${ArabicFormat.month(first)} ${ArabicFormat.number(first.year)}',
              style: AppText.small,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final (index, day) in listing.availability.indexed) ...[
              if (index > 0) const SizedBox(width: 10),
              Expanded(
                child: _DayCard(
                  day: day,
                  onTap: () => AppNavigator.push<void>(
                    context,
                    BookingReviewScreen(listing: listing, day: day),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.onTap});

  final DayAvailability day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final free = day.isAvailable;
    return AppCard(
      onTap: free ? onTap : null,
      color: free ? AppColors.primarySoft : AppColors.surface,
      borderColor: free ? AppColors.primary : AppColors.border,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      child: Column(
        children: [
          Text(
            ArabicFormat.weekday(day.start),
            style: AppText.smallBold.copyWith(
              fontSize: 13,
              color: free ? AppColors.primary : AppColors.muted,
            ),
          ),
          Text(
            ArabicFormat.number(day.start.day),
            style: AppText.display.copyWith(
              fontSize: 22,
              color: free ? AppColors.primary : AppColors.muted,
            ),
          ),
          Text(
            free ? 'متاح' : 'محجوز',
            style: AppText.small.copyWith(
              color: free ? AppColors.success : AppColors.muted,
              fontWeight: free ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _RentalPeriod extends StatelessWidget {
  const _RentalPeriod({required this.day});

  final DayAvailability day;

  String _format(DateTime d) => '${ArabicFormat.date(d)}، ${ArabicFormat.time(d)}';

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        InfoRow('الاستلام', _format(day.start)),
        InfoRow('الإرجاع', _format(day.end)),
        const InfoRow('المدة', 'يوم واحد', valueColor: AppColors.primary),
      ],
    ),
  );
}
