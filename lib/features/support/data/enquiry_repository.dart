class Enquiry {
  const Enquiry({
    required this.type,
    required this.name,
    required this.phone,
    required this.from,
    required this.to,
    required this.start,
    required this.adults,
    required this.children,
    required this.message,
  });

  final String type;
  final String name;
  final String phone;
  final String from;
  final String to;
  final DateTime? start;
  final int adults;
  final int children;
  final String message;
}

/// Sends enquiries. Throws an AppException with a message to show on failure.
abstract interface class EnquiryRepository {
  Future<void> send(Enquiry enquiry);
}

/// Stand-in that sends nothing.
class DemoEnquiryRepository implements EnquiryRepository {
  const DemoEnquiryRepository();

  @override
  Future<void> send(Enquiry enquiry) =>
      Future.delayed(const Duration(milliseconds: 600));
}

// TODO(backend): post to /contact.
EnquiryRepository enquiryRepository = const DemoEnquiryRepository();
