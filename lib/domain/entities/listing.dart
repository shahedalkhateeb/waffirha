enum ListingType {
  service(badge: 'خدمات', singular: 'خدمة'),
  sale(badge: 'للبيع', singular: 'منتج للبيع'),
  rental(badge: 'إيجار', singular: 'إيجار');

  const ListingType({required this.badge, required this.singular});
  final String badge;
  final String singular;
}

/// Decides which request journey the customer goes through.
enum DealFlow { printing, venue, purchase, toolRental }

enum PriceUnit {
  total(''),
  perPage(' للصفحة'),
  perDay(' لليوم');

  const PriceUnit(this.suffix);
  final String suffix;
}

enum FactKind { place, hours, print, pickup, capacity, storage, battery, condition, contents, returns }

class ListingFact {
  const ListingFact(this.kind, this.text);
  final FactKind kind;
  final String text;
}

class DayAvailability {
  const DayAvailability(this.start, this.end, {required this.isAvailable});
  final DateTime start;
  final DateTime end;
  final bool isAvailable;
}

class Listing {
  const Listing({
    required this.id,
    required this.type,
    required this.title,
    required this.price,
    required this.image,
    required this.area,
    required this.cardPlace,
    required this.category,
    this.flow,
    this.unit = PriceUnit.total,
    String? fullTitle,
    this.statusLabel,
    this.ownerName = '',
    this.ownerSubtitle = '',
    this.ownerCaption = '',
    this.meetingPlace = '',
    this.facts = const [],
    this.availability = const [],
    this.description = '',
    this.isMine = false,
  }) : fullTitle = fullTitle ?? title;

  final String id;
  final ListingType type;

  /// Null for listings published by the current user.
  final DealFlow? flow;
  final String title;
  final String fullTitle;
  final int price;
  final PriceUnit unit;
  final String image;
  final String area;
  final String cardPlace;
  final String category;
  final String? statusLabel;
  final String ownerName;
  final String ownerSubtitle;

  /// How the owner is mentioned in a sentence: "وصل عرضك إلى ...".
  final String ownerCaption;
  final String meetingPlace;
  final List<ListingFact> facts;
  final List<DayAvailability> availability;
  final String description;
  final bool isMine;
}
