import 'deal.dart';

/// A print request received by the user's own store.
class PrintJob {
  const PrintJob({
    required this.id,
    required this.customer,
    required this.message,
    required this.file,
    required this.pricePerPage,
    required this.receivedAt,
    required this.pickupAt,
    this.isQuoted = false,
  });

  final String id;
  final String customer;
  final String message;
  final Attachment file;
  final int pricePerPage;
  final DateTime receivedAt;
  final DateTime pickupAt;
  final bool isQuoted;

  int get total => file.pages * pricePerPage;

  PrintJob copyWith({DateTime? pickupAt, bool? isQuoted}) => PrintJob(
    id: id,
    customer: customer,
    message: message,
    file: file,
    pricePerPage: pricePerPage,
    receivedAt: receivedAt,
    pickupAt: pickupAt ?? this.pickupAt,
    isQuoted: isQuoted ?? this.isQuoted,
  );
}
