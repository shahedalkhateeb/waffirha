import 'package:flutter_test/flutter_test.dart';
import 'package:waffirha/core/utils/arabic_format.dart';
import 'package:waffirha/data/demo_deal_repository.dart';
import 'package:waffirha/data/sample_data.dart';
import 'package:waffirha/domain/entities/deal.dart';

void main() {
  final printing = SampleData.feed.firstWhere((l) => l.id == 'printing');
  final phone = SampleData.feed.firstWhere((l) => l.id == 'phone');

  Future<(DemoDealRepository, Deal)> offeredPrintDeal() async {
    final repository = DemoDealRepository(replyDelay: Duration.zero);
    final deal = await repository.open(printing);
    final offered = repository.updates.firstWhere((d) => d.status == DealStatus.offered);
    await repository.sendRequest(
      deal.id,
      const DealRequest(message: 'نسخة ملوّنة', file: SampleData.recentFile),
    );
    return (repository, await offered);
  }

  test('print offer = pages x price per page', () async {
    final (_, deal) = await offeredPrintDeal();
    expect(deal.offer!.price, 6);
  });

  test('accepted counter offer replaces the original terms', () async {
    final (repository, deal) = await offeredPrintDeal();
    await repository.sendCounter(deal.id, Offer(price: 5, start: DateTime(2027, 1, 12, 11, 15)));
    final agreed = repository.updates.firstWhere((d) => d.status == DealStatus.agreed);
    await repository.acceptCounter(deal.id);
    final result = await agreed;
    expect(result.isRevised, isTrue);
    expect(result.finalTerms!.price, 5);
  });

  test('restoring the offer drops the counter offer', () async {
    final (repository, deal) = await offeredPrintDeal();
    await repository.sendCounter(deal.id, Offer(price: 5, start: deal.offer!.start));
    final restored = repository.updates.firstWhere((d) => d.status == DealStatus.offered);
    await repository.restoreOffer(deal.id);
    final result = await restored;
    expect(result.counter, isNull);
    expect(result.finalTerms!.price, 6);
  });

  test('a closed deal cannot be accepted, and a new one starts', () async {
    final (repository, deal) = await offeredPrintDeal();
    await repository.declineOffer(deal.id);
    await expectLater(repository.acceptOffer(deal.id), throwsStateError);
    expect((await repository.open(printing)).id, isNot(deal.id));
  });

  test('phone seller answers with 630', () async {
    final repository = DemoDealRepository(replyDelay: Duration.zero);
    final deal = await repository.open(phone);
    final offered = repository.updates.firstWhere((d) => d.status == DealStatus.offered);
    await repository.sendRequest(
      deal.id,
      const DealRequest(message: 'بناسبك ٦٢٠؟', proposedPrice: 620),
    );
    expect((await offered).offer!.price, 630);
  });

  test('Arabic numbers and times', () {
    expect(ArabicFormat.parseNumber('٦٢٥'), 625);
    expect(ArabicFormat.parseNumber('625'), 625);
    expect(ArabicFormat.time(DateTime(2027, 1, 12, 10, 54)), '١٠:٥٤ ص');
    expect(ArabicFormat.fullDate(DateTime(2027, 1, 15)), 'الجمعة ١٥ يناير ٢٠٢٧');
    expect(ArabicFormat.normalize('مكتبة قَلَم'), 'مكتبه قلم');
  });
}
