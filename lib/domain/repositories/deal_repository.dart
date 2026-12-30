import '../entities/deal.dart';
import '../entities/listing.dart';

abstract interface class DealRepository {
  /// Emits a deal every time it changes, from either side.
  Stream<Deal> get updates;

  /// Resumes the open deal on [listing], or starts a new one.
  Future<Deal> open(Listing listing);

  // Customer side
  Future<void> sendRequest(String dealId, DealRequest request);
  Future<void> acceptOffer(String dealId);
  Future<void> declineOffer(String dealId);
  Future<void> sendCounter(String dealId, Offer counter);
  Future<void> markRead(String dealId);

  // Owner side
  Future<void> acceptCounter(String dealId);
  Future<void> restoreOffer(String dealId);
  Future<void> declineCounter(String dealId);

  void dispose();
}
