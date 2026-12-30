import 'package:flutter_test/flutter_test.dart';
import 'package:waffirha/app.dart';
import 'package:waffirha/data/demo_deal_repository.dart';
import 'package:waffirha/data/demo_listing_repository.dart';
import 'package:waffirha/data/demo_store_repository.dart';

void main() {
  testWidgets('home shows the nearby listings', (tester) async {
    await tester.pumpWidget(
      WaffirhaApp(
        listings: DemoListingRepository(),
        deals: DemoDealRepository(),
        store: DemoStoreRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('قريب منك'), findsOneWidget);
    expect(find.text('طباعة مستندات'), findsWidgets);
  });
}
