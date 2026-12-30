import '../entities/business_profile_entity.dart';
import '../entities/catalog_item_entity.dart';

/// Abstract contract for pricebook items and contractor business profile.
abstract interface class CatalogRepository {
  Future<List<CatalogItemEntity>> fetchItems();
  Future<CatalogItemEntity> saveItem(CatalogItemEntity item);
  Future<void> deleteItem(String itemId);
  Future<BusinessProfileEntity> fetchProfile();
  Future<BusinessProfileEntity> saveProfile(BusinessProfileEntity profile);
  Stream<void> watchChanges();
}
