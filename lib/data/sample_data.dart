import '../domain/entities/deal.dart';
import '../domain/entities/listing.dart';

abstract final class AppImages {
  static const printing = 'assets/images/printing1.jpg';
  static const hall = 'assets/images/hall1.jpg';
  static const phone = 'assets/images/phone1.jpg';
  static const drill = 'assets/images/drill1.jpg';
  static const all = [printing, hall, phone, drill];
}

/// Demo content taken from the design. Remove once the backend is connected.
abstract final class SampleData {
  static const recentFile = Attachment(name: 'Notes.pdf', pages: 3);

  static final feed = <Listing>[
    const Listing(
      id: 'printing',
      type: ListingType.service,
      flow: DealFlow.printing,
      title: 'طباعة مستندات',
      price: 2,
      unit: PriceUnit.perPage,
      image: AppImages.printing,
      area: 'الرمال',
      cardPlace: 'مكتبة قَلَم، الرمال',
      category: 'خدمات',
      statusLabel: 'مفتوح الآن',
      ownerName: 'مكتبة قَلَم',
      ownerSubtitle: 'الرمال، غزة',
      ownerCaption: 'مكتبة قَلَم',
      meetingPlace: 'مكتبة قَلَم، الرمال',
      facts: [
        ListingFact(FactKind.place, 'مكتبة قَلَم، الرمال، غزة'),
        ListingFact(FactKind.hours, 'اليوم حتى الساعة ٩ مساءً'),
        ListingFact(FactKind.print, 'طباعة ملوّنة على ورق A4، وجه واحد'),
        ListingFact(FactKind.pickup, 'الاستلام من المكتبة'),
      ],
    ),
    Listing(
      id: 'hall',
      type: ListingType.rental,
      flow: DealFlow.venue,
      title: 'صالة أفراح',
      fullTitle: 'صالة الياسمين للأفراح',
      price: 800,
      unit: PriceUnit.perDay,
      image: AppImages.hall,
      area: 'تل الهوا',
      cardPlace: 'صالة الياسمين، تل الهوا',
      category: 'إيجار مساحات',
      ownerName: 'صالة الياسمين',
      ownerSubtitle: 'تل الهوا، غزة',
      ownerCaption: 'صالة الياسمين',
      meetingPlace: 'صالة الياسمين، تل الهوا',
      facts: const [
        ListingFact(FactKind.place, 'تل الهوا، غزة'),
        ListingFact(FactKind.capacity, 'حتى ٣٠٠ ضيف، مع الطاولات والكراسي'),
        ListingFact(FactKind.hours, 'موعد الحفل من ٥ إلى ٩ مساءً'),
      ],
      availability: [
        for (final (day, free) in [(14, false), (15, true), (16, false)])
          DayAvailability(
            DateTime(2027, 1, day, 17),
            DateTime(2027, 1, day, 21),
            isAvailable: free,
          ),
      ],
    ),
    const Listing(
      id: 'phone',
      type: ListingType.sale,
      flow: DealFlow.purchase,
      title: 'هاتف مستعمل',
      price: 650,
      image: AppImages.phone,
      area: 'الرمال',
      cardPlace: 'الرمال، غزة',
      category: 'بيع وشراء',
      statusLabel: 'قابل للتفاوض',
      ownerName: 'سا',
      ownerSubtitle: 'بائع الهاتف، الرمال',
      ownerCaption: 'بائع الهاتف',
      meetingPlace: 'مكتبة قَلَم، الرمال',
      facts: [
        ListingFact(FactKind.place, 'الرمال، غزة'),
        ListingFact(FactKind.storage, 'سعة ١٢٨ جيجابايت، لون أزرق'),
        ListingFact(FactKind.battery, 'صحة البطارية ٨٨٪'),
        ListingFact(FactKind.condition, 'حالة جيدة جدًا، مع كابل الشحن'),
      ],
    ),
    Listing(
      id: 'drill',
      type: ListingType.rental,
      flow: DealFlow.toolRental,
      title: 'دريل كهربائي',
      price: 15,
      unit: PriceUnit.perDay,
      image: AppImages.drill,
      area: 'النصر',
      cardPlace: 'النصر، غزة',
      category: 'إيجار أدوات',
      statusLabel: 'متاح',
      ownerName: 'مح',
      ownerSubtitle: 'مالك الأداة، النصر',
      ownerCaption: 'مالك الدريل',
      meetingPlace: 'النصر، غزة',
      facts: const [
        ListingFact(FactKind.place, 'النصر، غزة'),
        ListingFact(FactKind.contents, 'يشمل البطارية والشاحن وحقيبة الأدوات'),
        ListingFact(FactKind.returns, 'الإرجاع في نفس مكان الاستلام'),
      ],
      availability: [
        DayAvailability(DateTime(2027, 1, 14, 9), DateTime(2027, 1, 15, 9), isAvailable: true),
      ],
    ),
  ];

  static const mine = <Listing>[
    Listing(
      id: 'mine-printing',
      type: ListingType.service,
      title: 'طباعة مستندات',
      price: 2,
      unit: PriceUnit.perPage,
      image: AppImages.printing,
      area: 'الرمال',
      cardPlace: 'مكتبة قَلَم، الرمال',
      category: 'خدمات',
      isMine: true,
    ),
    Listing(
      id: 'mine-drill',
      type: ListingType.sale,
      title: 'دريل جديد',
      price: 180,
      image: AppImages.drill,
      area: 'النصر',
      cardPlace: 'النصر، غزة',
      category: 'بيع وشراء',
      isMine: true,
    ),
    Listing(
      id: 'mine-hall',
      type: ListingType.rental,
      title: 'صالة الياسمين',
      price: 800,
      unit: PriceUnit.perDay,
      image: AppImages.hall,
      area: 'تل الهوا',
      cardPlace: 'تل الهوا، غزة',
      category: 'إيجار مساحات',
      isMine: true,
    ),
  ];
}
