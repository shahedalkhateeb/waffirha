import 'package:flutter/material.dart';

import 'app.dart';
import 'data/demo_deal_repository.dart';
import 'data/demo_listing_repository.dart';
import 'data/demo_store_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The only place that knows which data source is used.
  runApp(
    WaffirhaApp(
      listings: DemoListingRepository(),
      deals: DemoDealRepository(),
      store: DemoStoreRepository(),
    ),
  );
}
