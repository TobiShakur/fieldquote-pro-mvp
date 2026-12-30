import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../catalog/domain/entities/catalog_item_entity.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/entities/quote_line_item_category.dart';
import '../../domain/entities/quote_line_item_entity.dart';
import '../../domain/errors/quotes_error.dart';

/// Actions accepted by [QuoteBuilderBloc].
@immutable
sealed class QuoteBuilderAction extends Equatable {
  const QuoteBuilderAction();

  @override
  List<Object?> get props => const <Object?>[];
}

final class InitQuoteBuilderAction extends QuoteBuilderAction {
  const InitQuoteBuilderAction({
    this.editingDraft,
    this.preselectedClientId,
    this.initialCatalogItem,
  });

  final QuoteEntity? editingDraft;
  final String? preselectedClientId;
  final CatalogItemEntity? initialCatalogItem;

  @override
  List<Object?> get props => <Object?>[
    editingDraft,
    preselectedClientId,
    initialCatalogItem,
  ];
}

final class SelectBuilderClientAction extends QuoteBuilderAction {
  const SelectBuilderClientAction(this.clientId);
  final String clientId;

  @override
  List<Object?> get props => <Object?>[clientId];
}

final class UpdateBuilderMetaAction extends QuoteBuilderAction {
  const UpdateBuilderMetaAction({
    this.title,
    this.siteAddress,
    this.notes,
    this.validUntilDays,
    this.discountPercent,
    this.taxPercent,
  });

  final String? title;
  final String? siteAddress;
  final String? notes;
  final int? validUntilDays;
  final double? discountPercent;
  final double? taxPercent;

  @override
  List<Object?> get props => <Object?>[
    title,
    siteAddress,
    notes,
    validUntilDays,
    discountPercent,
    taxPercent,
  ];
}

final class AddBlankLineItemAction extends QuoteBuilderAction {
  const AddBlankLineItemAction(this.category);
  final QuoteLineItemCategory category;

  @override
  List<Object?> get props => <Object?>[category];
}

final class InsertCatalogItemAction extends QuoteBuilderAction {
  const InsertCatalogItemAction(this.item);
  final CatalogItemEntity item;

  @override
  List<Object?> get props => <Object?>[item];
}

final class UpdateLineItemAction extends QuoteBuilderAction {
  const UpdateLineItemAction(this.updated);
  final QuoteLineItemEntity updated;

  @override
  List<Object?> get props => <Object?>[updated];
}

final class RemoveLineItemAction extends QuoteBuilderAction {
  const RemoveLineItemAction(this.itemId);
  final String itemId;

  @override
  List<Object?> get props => <Object?>[itemId];
}

final class SubmitQuoteDraftAction extends QuoteBuilderAction {
  const SubmitQuoteDraftAction({this.openPreview = false});
  final bool openPreview;

  @override
  List<Object?> get props => <Object?>[openPreview];
}

final class EmitBuilderErrorAction extends QuoteBuilderAction {
  const EmitBuilderErrorAction(this.error);
  final QuotesError error;

  @override
  List<Object?> get props => <Object?>[error];
}

final class ClearBuilderErrorAction extends QuoteBuilderAction {
  const ClearBuilderErrorAction();
}

final class RefreshBuilderSourcesAction extends QuoteBuilderAction {
  const RefreshBuilderSourcesAction();
}
