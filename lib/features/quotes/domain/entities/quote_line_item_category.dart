/// Billing classification shared by catalog items and quote line items.
enum QuoteLineItemCategory {
  labor('Labor'),
  material('Material'),
  equipment('Equipment');

  const QuoteLineItemCategory(this.label);
  final String label;

  static QuoteLineItemCategory fromWire(String? raw) {
    return switch (raw) {
      'material' => QuoteLineItemCategory.material,
      'equipment' => QuoteLineItemCategory.equipment,
      _ => QuoteLineItemCategory.labor,
    };
  }
}
