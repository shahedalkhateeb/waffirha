import 'listing.dart';

enum DealStatus {
  /// Chat is open, nothing was requested yet.
  draft,

  /// Customer sent the request and waits for the owner's offer.
  requested,

  /// Owner sent an offer, the customer has to answer.
  offered,

  /// Customer proposed other terms, the owner has to answer.
  countered,
  agreed,
  declined,
}

class Attachment {
  const Attachment({required this.name, required this.pages, this.kind = 'PDF'});
  final String name;
  final int pages;
  final String kind;
}

class ChatMessage {
  const ChatMessage({required this.text, required this.sentAt, required this.isMine, this.file});
  final String text;
  final DateTime sentAt;
  final bool isMine;
  final Attachment? file;
}

/// Price and time proposed by either side.
class Offer {
  const Offer({required this.price, required this.start, this.end, this.note = ''});
  final int price;
  final DateTime start;
  final DateTime? end;
  final String note;
}

/// What the customer asks for when opening a deal.
class DealRequest {
  const DealRequest({required this.message, this.file, this.start, this.end, this.proposedPrice});
  final String message;
  final Attachment? file;
  final DateTime? start;
  final DateTime? end;
  final int? proposedPrice;
}

class Deal {
  const Deal({
    required this.id,
    required this.listing,
    required this.status,
    required this.updatedAt,
    this.messages = const [],
    this.request,
    this.offer,
    this.counter,
    this.isUnread = false,
  });

  final String id;
  final Listing listing;
  final DealStatus status;
  final DateTime updatedAt;
  final List<ChatMessage> messages;
  final DealRequest? request;

  /// The owner's offer.
  final Offer? offer;

  /// The customer's counter offer, if any.
  final Offer? counter;
  final bool isUnread;

  bool get isClosed => status == DealStatus.agreed || status == DealStatus.declined;

  /// True when the agreement is on the customer's terms.
  bool get isRevised => status == DealStatus.agreed && counter != null;

  Offer? get finalTerms => counter ?? offer;

  Deal copyWith({
    DealStatus? status,
    DateTime? updatedAt,
    List<ChatMessage>? messages,
    DealRequest? request,
    Offer? offer,
    Offer? counter,
    bool clearCounter = false,
    bool? isUnread,
  }) => Deal(
    id: id,
    listing: listing,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
    messages: messages ?? this.messages,
    request: request ?? this.request,
    offer: offer ?? this.offer,
    counter: clearCounter ? null : counter ?? this.counter,
    isUnread: isUnread ?? this.isUnread,
  );
}
