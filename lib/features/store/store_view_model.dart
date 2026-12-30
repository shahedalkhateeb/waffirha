import 'package:flutter/foundation.dart';

import '../../domain/entities/print_job.dart';
import '../../domain/repositories/store_repository.dart';

class StoreViewModel extends ChangeNotifier {
  StoreViewModel(this._repository);

  final StoreRepository _repository;
  PrintJob? _job;

  PrintJob? get job => _job;

  Future<void> load() async {
    _job = await _repository.fetchIncomingJob();
    notifyListeners();
  }

  void changePickup(DateTime time) {
    _job = _job?.copyWith(pickupAt: time);
    notifyListeners();
  }

  Future<bool> sendQuote() async {
    final job = _job;
    if (job == null || job.isQuoted) return false;
    try {
      _job = await _repository.sendQuote(job);
    } catch (_) {
      return false;
    }
    notifyListeners();
    return true;
  }
}
