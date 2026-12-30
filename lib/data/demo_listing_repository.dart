import '../domain/entities/listing.dart';
import '../domain/repositories/listing_repository.dart';
import 'sample_data.dart';

class DemoListingRepository implements ListingRepository {
  final List<Listing> _feed = [...SampleData.feed];
  final List<Listing> _mine = [...SampleData.mine];

  @override
  Future<List<Listing>> fetchFeed() async => List.unmodifiable(_feed);

  @override
  Future<List<Listing>> fetchMine() async => List.unmodifiable(_mine);

  @override
  Future<void> publish(Listing listing) async {
    _mine.insert(0, listing);
    _feed.add(listing);
  }
}
