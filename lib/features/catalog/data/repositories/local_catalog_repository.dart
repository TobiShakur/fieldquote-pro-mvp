import '../../../../core/data/data_change_event.dart';
import '../../../../core/data/fieldquote_store.dart';
import '../../domain/entities/business_profile_entity.dart';
import '../../domain/entities/catalog_item_entity.dart';
import '../../domain/errors/catalog_error.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/usecases/validate_business_profile_usecase.dart';
import '../../domain/usecases/validate_catalog_item_usecase.dart';
import '../models/business_profile_dto.dart';
import '../models/catalog_item_dto.dart';

/// In-memory reactive [CatalogRepository] backed by [FieldQuoteStore].
final class LocalCatalogRepository implements CatalogRepository {
  LocalCatalogRepository({
    required this._store,
    this._itemValidator = const ValidateCatalogItemUseCase(),
    this._profileValidator = const ValidateBusinessProfileUseCase(),
  });

  final FieldQuoteStore _store;
  final ValidateCatalogItemUseCase _itemValidator;
  final ValidateBusinessProfileUseCase _profileValidator;

  @override
  Future<List<CatalogItemEntity>> fetchItems() async {
    final items = _store.catalogItems.map((dto) => dto.toEntity()).toList()
      ..sort((a, b) => a.sku.compareTo(b.sku));
    return items;
  }

  @override
  Future<CatalogItemEntity> saveItem(CatalogItemEntity item) async {
    final existingItems =
        _store.catalogItems.map((dto) => dto.toEntity()).toList();
    final isEditing =
        item.id.isNotEmpty && _store.catalogItemById(item.id) != null;

    _itemValidator(
      candidate: item,
      existingItems: existingItems,
      editingItemId: isEditing ? item.id : null,
    );

    final normalized = item.copyWith(
      id: isEditing ? item.id : _store.allocateId('cat'),
      sku: item.sku.trim().toUpperCase(),
      name: item.name.trim(),
      unit: item.unit.trim().toLowerCase(),
    );
    _store.putCatalogItem(CatalogItemDto.fromEntity(normalized));
    return normalized;
  }

  @override
  Future<void> deleteItem(String itemId) async {
    final removed = _store.removeCatalogItem(itemId);
    if (!removed) {
      throw CatalogNotFoundError(itemId);
    }
  }

  @override
  Future<BusinessProfileEntity> fetchProfile() async =>
      _store.profile.toEntity();

  @override
  Future<BusinessProfileEntity> saveProfile(
    BusinessProfileEntity profile,
  ) async {
    _profileValidator(profile);
    final normalized = profile.copyWith(
      companyName: profile.companyName.trim(),
      tradeTagline: profile.tradeTagline.trim(),
      licenseNumber: profile.licenseNumber.trim(),
      email: profile.email.trim(),
      phone: profile.phone.trim(),
      address: profile.address.trim(),
      paymentTerms: profile.paymentTerms.trim(),
    );
    _store.putProfile(BusinessProfileDto.fromEntity(normalized));
    return normalized;
  }

  @override
  Stream<void> watchChanges() => _store.changes.where(
    (event) =>
        event == DataChangeEvent.catalog || event == DataChangeEvent.profile,
  );
}
