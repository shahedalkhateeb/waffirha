import 'package:flutter/foundation.dart';

import '../../core/utils/arabic_format.dart';
import '../../domain/entities/listing.dart';
import '../../domain/repositories/listing_repository.dart';

class ListingsViewModel extends ChangeNotifier {
  ListingsViewModel(this._repository);

  final ListingRepository _repository;

  List<Listing> _feed = const [];
  List<Listing> _mine = const [];
  String _query = '';
  bool _isLoading = false;
  String? _error;

  List<Listing> get feed => _feed;
  List<Listing> get mine => _mine;
  String get query => _query;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Listing> get searchResults {
    final needle = ArabicFormat.normalize(_query);
    if (needle.isEmpty) return _feed;
    return _feed.where((item) {
      final text = [
        item.fullTitle, item.title, item.category, item.cardPlace, item.ownerName, item.type.badge, //
      ].join(' ');
      return ArabicFormat.normalize(text).contains(needle);
    }).toList();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _feed = await _repository.fetchFeed();
      _mine = await _repository.fetchMine();
    } catch (_) {
      _error = 'ما قدرنا نحمّل الإعلانات. جرّبي مرة ثانية.';
    }
    _isLoading = false;
    notifyListeners();
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  /// Returns false when publishing failed.
  Future<bool> publish(Listing listing) async {
    try {
      await _repository.publish(listing);
    } catch (_) {
      return false;
    }
    await load();
    return true;
  }
}
