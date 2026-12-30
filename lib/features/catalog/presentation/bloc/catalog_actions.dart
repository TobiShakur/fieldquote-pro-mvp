import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../quotes/domain/entities/quote_line_item_category.dart';
import '../../domain/entities/business_profile_entity.dart';
import '../../domain/entities/catalog_item_entity.dart';

/// Active segment inside the Catalog & Settings screen.
enum CatalogTab { pricebook, profile }

/// Actions accepted by [CatalogBloc].
@immutable
sealed class CatalogAction extends Equatable {
  const CatalogAction();

  @override
  List<Object?> get props => const <Object?>[];
}

final class LoadCatalogAction extends CatalogAction {
  const LoadCatalogAction();
}

final class SelectCatalogTabAction extends CatalogAction {
  const SelectCatalogTabAction(this.tab);
  final CatalogTab tab;

  @override
  List<Object?> get props => <Object?>[tab];
}

final class SelectCatalogCategoryAction extends CatalogAction {
  const SelectCatalogCategoryAction(this.category);
  final QuoteLineItemCategory? category;

  @override
  List<Object?> get props => <Object?>[category];
}

final class UpdateCatalogSearchAction extends CatalogAction {
  const UpdateCatalogSearchAction(this.query);
  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

final class SaveCatalogItemAction extends CatalogAction {
  const SaveCatalogItemAction(this.item);
  final CatalogItemEntity item;

  @override
  List<Object?> get props => <Object?>[item];
}

final class DeleteCatalogItemAction extends CatalogAction {
  const DeleteCatalogItemAction(this.itemId);
  final String itemId;

  @override
  List<Object?> get props => <Object?>[itemId];
}

final class SaveBusinessProfileAction extends CatalogAction {
  const SaveBusinessProfileAction(this.profile);
  final BusinessProfileEntity profile;

  @override
  List<Object?> get props => <Object?>[profile];
}

final class ClearCatalogErrorAction extends CatalogAction {
  const ClearCatalogErrorAction();
}

final class ClearCatalogToastAction extends CatalogAction {
  const ClearCatalogToastAction();
}

final class CatalogExternalChangeAction extends CatalogAction {
  const CatalogExternalChangeAction();
}
