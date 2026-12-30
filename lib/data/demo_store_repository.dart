import '../core/config/app_clock.dart';
import '../domain/entities/print_job.dart';
import '../domain/repositories/store_repository.dart';
import 'sample_data.dart';

class DemoStoreRepository implements StoreRepository {
  PrintJob _job = PrintJob(
    id: 'job-1',
    customer: 'نس',
    message: 'بدي نسخة واحدة بالألوان على ورق A4.\nقديش التكلفة ومتى بقدر أستلمها؟',
    file: SampleData.recentFile,
    pricePerPage: 2,
    receivedAt: AppClock.now(),
    pickupAt: AppClock.now().add(const Duration(minutes: 30)),
  );

  @override
  Future<PrintJob> fetchIncomingJob() async => _job;

  @override
  Future<PrintJob> sendQuote(PrintJob job) async => _job = job.copyWith(isQuoted: true);
}
