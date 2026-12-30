import '../entities/listing.dart';

abstract interface class ListingRepository {
  /// Listings shown in home and explore.
  Future<List<Listing>> fetchFeed();

  /// Listings published by the current user.
  Future<List<Listing>> fetchMine();

  Future<void> publish(Listing listing);
}
