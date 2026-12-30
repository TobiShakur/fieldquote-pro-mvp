/// Lifecycle state of a customer quote.
enum QuoteStatus {
  draft('Draft'),
  sent('Sent'),
  approved('Approved'),
  declined('Declined');

  const QuoteStatus(this.label);
  final String label;

  static QuoteStatus fromWire(String? raw) {
    return switch (raw) {
      'sent' => QuoteStatus.sent,
      'approved' => QuoteStatus.approved,
      'declined' => QuoteStatus.declined,
      _ => QuoteStatus.draft,
    };
  }
}
