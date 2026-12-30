import 'dart:async';

import '../core/config/app_clock.dart';
import '../domain/entities/deal.dart';
import '../domain/entities/listing.dart';
import '../domain/repositories/deal_repository.dart';

/// Keeps deals in memory and plays the owner's part after [replyDelay].
///
/// Replace it with a Firebase / Supabase / REST implementation of
/// [DealRepository]; no screen has to change.
class DemoDealRepository implements DealRepository {
  DemoDealRepository({this.replyDelay = const Duration(milliseconds: 1400)});

  final Duration replyDelay;
  final Map<String, Deal> _deals = {};
  final Set<Timer> _timers = {};
  final StreamController<Deal> _controller = StreamController.broadcast();
  int _nextId = 1;

  @override
  Stream<Deal> get updates => _controller.stream;

  @override
  Future<Deal> open(Listing listing) async {
    for (final deal in _deals.values) {
      if (deal.listing.id == listing.id && !deal.isClosed) return deal;
    }
    final deal = Deal(
      id: 'deal-${_nextId++}',
      listing: listing,
      status: DealStatus.draft,
      updatedAt: AppClock.now(),
      messages: _greeting(listing),
    );
    return _save(deal);
  }

  @override
  Future<void> sendRequest(String dealId, DealRequest request) async {
    final deal = _require(dealId, DealStatus.draft);
    _save(
      deal.copyWith(
        status: DealStatus.requested,
        request: request,
        messages: [...deal.messages, _message(request.message, mine: true, file: request.file)],
      ),
    );
    late final Timer timer;
    timer = Timer(replyDelay, () {
      _timers.remove(timer);
      _replyWithOffer(dealId);
    });
    _timers.add(timer);
  }

  @override
  Future<void> acceptOffer(String dealId) async =>
      _save(_require(dealId, DealStatus.offered).copyWith(status: DealStatus.agreed));

  @override
  Future<void> declineOffer(String dealId) async =>
      _save(_require(dealId, DealStatus.offered).copyWith(status: DealStatus.declined));

  @override
  Future<void> sendCounter(String dealId, Offer counter) async => _save(
    _require(dealId, DealStatus.offered).copyWith(status: DealStatus.countered, counter: counter),
  );

  @override
  Future<void> acceptCounter(String dealId) async =>
      _save(_require(dealId, DealStatus.countered).copyWith(status: DealStatus.agreed));

  @override
  Future<void> restoreOffer(String dealId) async => _save(
    _require(dealId, DealStatus.countered).copyWith(status: DealStatus.offered, clearCounter: true),
  );

  @override
  Future<void> declineCounter(String dealId) async =>
      _save(_require(dealId, DealStatus.countered).copyWith(status: DealStatus.declined));

  @override
  Future<void> markRead(String dealId) async {
    final deal = _deals[dealId];
    if (deal != null && deal.isUnread) _save(deal.copyWith(isUnread: false));
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _controller.close();
  }

  Deal _save(Deal deal) {
    _deals[deal.id] = deal;
    _controller.add(deal);
    return deal;
  }

  Deal _require(String id, DealStatus expected) {
    final deal = _deals[id];
    if (deal == null || deal.status != expected) {
      throw StateError('Deal $id is not in status ${expected.name}');
    }
    return deal;
  }

  ChatMessage _message(String text, {required bool mine, Attachment? file}) =>
      ChatMessage(text: text, sentAt: AppClock.now(), isMine: mine, file: file);

  List<ChatMessage> _greeting(Listing listing) => switch (listing.flow) {
    DealFlow.printing => [
      _message('مرحبًا، بدي أطبع ملف قبل الامتحان.', mine: true),
      _message('أهلًا في مكتبة قَلَم. ابعتي الملف وخبرينا كيف بدك نطبعه.', mine: false),
    ],
    DealFlow.purchase => [
      _message('مرحبا، هل في خدوش على الشاشة؟ وممكن أفحص الجهاز قبل الشراء؟', mine: true),
      _message('الشاشة سليمة. أكيد، بتقدري تفحصيه قبل ما تدفعي. السعر قابل للتفاوض.', mine: false),
    ],
    _ => const [],
  };

  void _replyWithOffer(String dealId) {
    final deal = _require(dealId, DealStatus.requested);
    final listing = deal.listing;
    final request = deal.request!;
    final now = AppClock.now();
    final reply = <ChatMessage>[];

    final Offer offer;
    switch (listing.flow!) {
      case DealFlow.printing:
        offer = Offer(
          price: listing.price * request.file!.pages,
          start: now.add(const Duration(minutes: 30)),
        );
      case DealFlow.venue:
        reply.add(
          _message(
            'أهلًا فيكِ، الجمعة متاحة من ٥ إلى ٩ مساءً. أكيد، الطاولات والكراسي مشمولة بالسعر.',
            mine: false,
          ),
        );
        offer = Offer(price: listing.price, start: request.start!, end: request.end);
      case DealFlow.purchase:
        // The demo seller meets the customer 20 shekels under the listed price.
        final proposed = request.proposedPrice!;
        final floor = listing.price - 20;
        offer = Offer(
          price: proposed > floor ? proposed : floor,
          start: DateTime(now.year, now.month, now.day, 16),
        );
      case DealFlow.toolRental:
        offer = Offer(price: listing.price, start: request.start!, end: request.end);
    }

    _save(
      deal.copyWith(
        status: DealStatus.offered,
        offer: offer,
        messages: [...deal.messages, ...reply],
        isUnread: true,
      ),
    );
  }
}
