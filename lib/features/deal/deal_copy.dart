import 'package:flutter/widgets.dart';

import '../../core/config/app_clock.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/arabic_format.dart';
import '../../domain/entities/deal.dart';
import '../../domain/entities/listing.dart';

typedef Fact = ({String label, String value});

/// All texts that differ between printing, venue, purchase and tool rental.
/// Screens stay generic and ask this class what to show.
class DealCopy {
  DealCopy(this.deal) : listing = deal.listing, flow = deal.listing.flow!;

  final Deal deal;
  final Listing listing;
  final DealFlow flow;

  static const venueHours = Duration(hours: 4);
  static const rentalPeriod = Duration(days: 1);

  T _by<T>({required T printing, required T venue, required T purchase, required T tool}) =>
      switch (flow) {
        DealFlow.printing => printing,
        DealFlow.venue => venue,
        DealFlow.purchase => purchase,
        DealFlow.toolRental => tool,
      };

  static String price(Listing listing) =>
      '${ArabicFormat.money(listing.price)}${listing.unit.suffix}';

  // ---- Chat strip -------------------------------------------------------

  IconData get stripIcon => _by(
    printing: AppIcons.printer,
    venue: AppIcons.calendarDays,
    purchase: AppIcons.smartphone,
    tool: AppIcons.drill,
  );

  String get stripTitle => flow == DealFlow.venue ? 'حجز صالة أفراح' : listing.title;

  String get stripTrailing {
    final start = deal.request?.start;
    return flow == DealFlow.venue && start != null ? ArabicFormat.date(start) : price(listing);
  }

  // ---- Offer card -------------------------------------------------------

  String get offerTitle => _by(
    printing: 'عرض سعر',
    venue: 'عرض حجز الصالة',
    purchase: 'عرض البائع',
    tool: 'عرض الإيجار',
  );

  IconData get offerIcon => _by(
    printing: AppIcons.receiptText,
    venue: AppIcons.receiptText,
    purchase: AppIcons.tag,
    tool: AppIcons.drill,
  );

  String get offerIntro => _by(
    printing: 'طباعة ملوّنة، نسخة واحدة',
    venue: 'صالة الياسمين، تل الهوا، غزة',
    purchase:
        'آخر سعر ${ArabicFormat.money(deal.offer!.price)}. بنلتقي عند مكتبة قَلَم عشان تفحصي الجهاز قبل الشراء.',
    tool: 'أكيد، البطارية والشاحن مشمولين.',
  );

  List<Fact> get offerFacts {
    final offer = deal.offer!;
    return _by(
      printing: [
        (label: 'المجموع', value: ArabicFormat.money(offer.price)),
        (label: 'الاستلام', value: slot(offer)),
      ],
      venue: [
        (label: 'تاريخ الحفل', value: ArabicFormat.fullDate(offer.start)),
        (label: 'الوقت', value: 'من ${ArabicFormat.range(offer.start, _end(offer))}'),
        (label: 'السعة', value: 'حتى ٣٠٠ ضيف'),
      ],
      purchase: [
        (label: 'السعر المقترح', value: ArabicFormat.money(offer.price)),
        (label: 'موعد الفحص', value: slot(offer)),
        (label: 'المكان', value: listing.meetingPlace),
      ],
      tool: [
        (label: 'الاستلام', value: _dayAndTime(offer.start)),
        (label: 'الإرجاع', value: _dayAndTime(_end(offer))),
      ],
    );
  }

  /// Label of the lavender total strip, when the offer card has one.
  String? get offerTotalLabel =>
      _by(printing: null, venue: 'الإجمالي', purchase: null, tool: 'الإجمالي ليوم واحد');

  String get acceptLabel => _by(
    printing: 'قبول العرض',
    venue: 'قبول العرض وتأكيد الحجز',
    purchase: 'قبول العرض وتحديد الموعد',
    tool: 'قبول عرض الإيجار',
  );

  // ---- Negotiation ------------------------------------------------------

  String get summary => _by(
    printing: '${ArabicFormat.pages(deal.request?.file?.pages ?? 1)} ملوّنة • نسخة واحدة',
    venue: '${ArabicFormat.fullDate((deal.offer ?? _requested).start)} • ٤ ساعات',
    purchase: '١٢٨ جيجابايت • فحص قبل الشراء',
    tool: 'إيجار ٢٤ ساعة • البطارية والشاحن',
  );

  String counterTimeLabel(Offer offer) => _by(
    printing: 'استلام اليوم',
    venue: 'بدء الحفل • ${ArabicFormat.dayMonth(offer.start)}',
    purchase: 'الفحص اليوم',
    tool: 'الاستلام • ${ArabicFormat.dayMonth(offer.start)}',
  );

  String get counterNoteHint => _by(
    printing: 'ممكن أستلم النسخة بعد المحاضرة؟',
    venue: 'بناسبكم نبدأ الحفل أبكر بساعة؟',
    purchase: 'بقدر أقابلك الساعة خمسة لفحص الجهاز.',
    tool: 'برجع الدريل ثاني يوم بنفس الساعة.',
  );

  DateTime? endFor(DateTime start) => _by(
    printing: null,
    venue: start.add(venueHours),
    purchase: null,
    tool: start.add(rentalPeriod),
  );

  /// Compact time of an offer: "اليوم ١٠:٥٤ ص", "٥ إلى ٩ مساءً", "١٤ يناير ٩ ص".
  String slot(Offer offer) => switch (flow) {
    DealFlow.venue => ArabicFormat.range(offer.start, _end(offer)),
    DealFlow.toolRental =>
      '${ArabicFormat.dayMonth(offer.start)} ${ArabicFormat.time(offer.start)}',
    _ => '${_day(offer.start)} ${ArabicFormat.time(offer.start)}',
  };

  // ---- Agreement --------------------------------------------------------

  bool get _revised => deal.isRevised;

  String get agreedHeader =>
      _revised ? 'تفاصيل الاتفاق' : (flow == DealFlow.venue ? 'تأكيد الحجز' : 'تأكيد الاتفاق');

  IconData get agreedIcon => _revised
      ? AppIcons.check
      : _by(
          printing: AppIcons.check,
          venue: AppIcons.calendarCheck,
          purchase: AppIcons.handshake,
          tool: AppIcons.calendarCheck,
        );

  String get agreedTitle => _revised
      ? _by(
          printing: 'تم الاتفاق على الطباعة',
          venue: 'تأكّد حجز الصالة',
          purchase: 'تأكّد موعد فحص الهاتف',
          tool: 'تأكّد إيجار الدريل',
        )
      : _by(
          printing: 'تم الاتفاق على الطباعة',
          venue: 'تم تأكيد حجز الصالة',
          purchase: 'تم الاتفاق على موعد الفحص',
          tool: 'تم تأكيد استئجار الدريل',
        );

  String get agreedSubtitle => _by(
    printing: 'مكتبة قَلَم، الرمال، غزة',
    venue: 'صالة الياسمين للأفراح، تل الهوا، غزة',
    purchase: 'هاتف مستعمل، ١٢٨ جيجابايت',
    tool: 'النصر، غزة',
  );

  String get agreedSlotLabel => _by(
    printing: 'موعد الاستلام المتفق عليه',
    venue: 'موعد الحفل',
    purchase: 'موعد اللقاء مع البائع',
    tool: 'موعد الاستلام',
  );

  String get agreedSlot {
    final start = deal.finalTerms!.start;
    return switch (flow) {
      DealFlow.venue => ArabicFormat.fullDate(start),
      DealFlow.toolRental =>
        '${ArabicFormat.weekday(start)} ${ArabicFormat.dayMonth(start)}، ${ArabicFormat.timeLong(start)}',
      _ => '${_day(start)} الساعة ${ArabicFormat.timeLong(start)}',
    };
  }

  String? get agreedSlotDetail {
    final terms = deal.finalTerms!;
    return flow == DealFlow.venue ? 'من ${ArabicFormat.range(terms.start, _end(terms))}' : null;
  }

  List<Fact> get agreedFacts {
    final terms = deal.finalTerms!;
    final file = deal.request?.file;
    if (_revised) {
      return [
        (label: 'الإعلان', value: flow == DealFlow.venue ? listing.fullTitle : listing.title),
        ..._by(
          printing: [(label: 'الملف', value: file?.name ?? '')],
          venue: [(label: 'تاريخ الحفل', value: ArabicFormat.fullDate(terms.start))],
          purchase: [(label: 'الحالة', value: 'الفحص قبل الشراء')],
          tool: [(label: 'الإرجاع', value: '${ArabicFormat.dayMonth(_end(terms))} ${ArabicFormat.time(_end(terms))}')],
        ),
        (label: 'المكان', value: listing.meetingPlace),
      ];
    }
    return _by(
      printing: [
        (label: 'الملف', value: file?.name ?? ''),
        (label: 'الصفحات', value: ArabicFormat.pages(file?.pages ?? 1)),
        (label: 'الطباعة', value: 'ألوان، نسخة واحدة'),
      ],
      venue: [
        (label: 'السعة', value: 'حتى ٣٠٠ ضيف'),
        (label: 'الطاولات والكراسي', value: 'مشمولة'),
      ],
      purchase: [
        (label: 'مكان اللقاء', value: listing.meetingPlace),
        (label: 'البائع', value: listing.ownerName),
        (label: 'الدفع', value: 'بعد الفحص عند الشراء'),
      ],
      tool: [
        (label: 'الإرجاع', value: _dayAndTime(_end(terms))),
        (label: 'المدة', value: '٢٤ ساعة'),
        (label: 'الملحقات', value: 'البطارية والشاحن'),
      ],
    );
  }

  String get agreedTotalLabel => _by(
    printing: 'المجموع',
    venue: 'الإجمالي',
    purchase: 'السعر المتفق عليه',
    tool: 'الإجمالي',
  );

  String get revisedHint => _by(
    printing: 'استلمي النسخة من المكتبة بالموعد المتفق عليه.',
    venue: 'السعر شامل الطاولات والكراسي حتى ٣٠٠ ضيف.',
    purchase: 'الدفع بعد فحص الجهاز والاتفاق على الشراء.',
    tool: 'رجّعي الدريل مع البطارية والشاحن في نفس المكان.',
  );

  // ---- Conversation list ------------------------------------------------

  String get conversationTitle =>
      flow == DealFlow.printing || flow == DealFlow.venue
      ? listing.ownerName
      : '${listing.ownerName} • ${listing.title}';

  String get conversationPreview => switch (deal.status) {
    DealStatus.offered => '$offerTitle • ${ArabicFormat.money(deal.offer!.price)}',
    DealStatus.countered => 'بانتظار ردّ صاحب الإعلان',
    DealStatus.agreed => '$agreedTitle • ${ArabicFormat.money(deal.finalTerms!.price)}',
    DealStatus.declined => 'تم رفض العرض',
    _ => deal.messages.isEmpty ? listing.title : deal.messages.last.text.replaceAll('\n', ' '),
  };

  // ---- Helpers ----------------------------------------------------------

  Offer get _requested =>
      Offer(price: listing.price, start: deal.request?.start ?? AppClock.now());

  DateTime _end(Offer offer) => offer.end ?? endFor(offer.start) ?? offer.start;

  String _dayAndTime(DateTime d) =>
      '${ArabicFormat.weekday(d)} ${ArabicFormat.dayMonth(d)}، ${ArabicFormat.time(d)}';

  String _day(DateTime d) {
    final now = AppClock.now();
    final isToday = d.year == now.year && d.month == now.month && d.day == now.day;
    return isToday ? 'اليوم' : ArabicFormat.dayMonth(d);
  }
}
