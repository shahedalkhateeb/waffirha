import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/deal.dart';
import '../../domain/entities/listing.dart';
import '../../domain/repositories/deal_repository.dart';

class DealsViewModel extends ChangeNotifier {
  DealsViewModel(this._repository) {
    _subscription = _repository.updates.listen((deal) {
      _deals[deal.id] = deal;
      notifyListeners();
    });
  }

  final DealRepository _repository;
  final Map<String, Deal> _deals = {};
  late final StreamSubscription<Deal> _subscription;
  bool _isBusy = false;

  bool get isBusy => _isBusy;

  /// Newest first.
  List<Deal> get conversations => _deals.values.toList().reversed.toList();

  bool get hasUnread => _deals.values.any((d) => d.isUnread);

  Deal byId(String id) => _deals[id]!;

  Future<Deal> open(Listing listing) async {
    final deal = await _repository.open(listing);
    _deals[deal.id] = deal;
    return deal;
  }

  Future<bool> sendRequest(String id, DealRequest request) =>
      _run(() => _repository.sendRequest(id, request));
  Future<bool> acceptOffer(String id) => _run(() => _repository.acceptOffer(id));
  Future<bool> declineOffer(String id) => _run(() => _repository.declineOffer(id));
  Future<bool> sendCounter(String id, Offer counter) =>
      _run(() => _repository.sendCounter(id, counter));
  Future<bool> acceptCounter(String id) => _run(() => _repository.acceptCounter(id));
  Future<bool> restoreOffer(String id) => _run(() => _repository.restoreOffer(id));
  Future<bool> declineCounter(String id) => _run(() => _repository.declineCounter(id));
  Future<void> markRead(String id) => _repository.markRead(id);

  /// Ignores repeated taps while an action is running.
  Future<bool> _run(Future<void> Function() action) async {
    if (_isBusy) return false;
    _isBusy = true;
    notifyListeners();
    var succeeded = false;
    try {
      await action();
      // Stream events are delivered asynchronously; let the update land first.
      await Future<void>.delayed(Duration.zero);
      succeeded = true;
    } catch (error, stack) {
      debugPrint('Deal action failed: $error\n$stack');
    }
    _isBusy = false;
    notifyListeners();
    return succeeded;
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
