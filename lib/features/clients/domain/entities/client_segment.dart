/// Segment classification for CRM accounts.
enum ClientSegment {
  residential('Residential'),
  commercial('Commercial');

  const ClientSegment(this.label);
  final String label;

  static ClientSegment fromWire(String? raw) {
    return switch (raw) {
      'commercial' => ClientSegment.commercial,
      _ => ClientSegment.residential,
    };
  }
}
