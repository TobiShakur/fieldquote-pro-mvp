import '../../../../core/errors/fieldquote_error.dart';

/// Typed errors emitted by pricebook catalog and business profile operations.
sealed class CatalogError implements FieldQuoteError {
  const CatalogError();
}

final class CatalogDuplicateSkuError extends CatalogError {
  const CatalogDuplicateSkuError(this.sku);

  final String sku;

  @override
  String get dialogTitle => 'Duplicate SKU';

  @override
  String get dialogText =>
      'SKU "$sku" is already assigned to another pricebook item.';
}

final class CatalogValidationError extends CatalogError {
  const CatalogValidationError(this.message);

  final String message;

  @override
  String get dialogTitle => 'Invalid catalog item';

  @override
  String get dialogText => message;
}

final class CatalogNotFoundError extends CatalogError {
  const CatalogNotFoundError(this.itemId);

  final String itemId;

  @override
  String get dialogTitle => 'Item not found';

  @override
  String get dialogText => 'This pricebook item could not be found.';
}

final class BusinessProfileValidationError extends CatalogError {
  const BusinessProfileValidationError(this.message);

  final String message;

  @override
  String get dialogTitle => 'Invalid business profile';

  @override
  String get dialogText => message;
}

final class CatalogUnexpectedError extends CatalogError {
  const CatalogUnexpectedError(this.detail);

  final String detail;

  @override
  String get dialogTitle => 'Catalog error';

  @override
  String get dialogText => 'Could not save catalog changes. Please try again.';
}
