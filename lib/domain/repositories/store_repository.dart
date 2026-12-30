import '../entities/print_job.dart';

abstract interface class StoreRepository {
  Future<PrintJob> fetchIncomingJob();
  Future<PrintJob> sendQuote(PrintJob job);
}
