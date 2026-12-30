import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../quotes/domain/entities/quote_line_item_category.dart';
import '../../domain/entities/business_profile_entity.dart';
import '../../domain/entities/catalog_item_entity.dart';
import '../../domain/errors/catalog_error.dart';
import 'catalog_actions.dart';

const Object _unset = Object();

/// Immutable state emitted by [CatalogBloc].
@immutable
final class CatalogState extends Equatable {
  const CatalogState({
    this.activeTab = CatalogTab.pricebook,
    this.items = const <CatalogItemEntity>[],
    this.activeCategory,
    this.searchQuery = '',
    this.profile,
    this.isLoading = false,
    this.isSavingItem = false,
    this.isSavingProfile = false,
    this.lastSavedItemId,
    this.feedbackMessage,
    this.error,
  });

  final CatalogTab activeTab;
  final List<CatalogItemEntity> items;
  final QuoteLineItemCategory? activeCategory;
  final String searchQuery;
  final BusinessProfileEntity? profile;
  final bool isLoading;
  final bool isSavingItem;
  final bool isSavingProfile;
  final String? lastSavedItemId;
  final String? feedbackMessage;
  final CatalogError? error;

  List<CatalogItemEntity> get filteredItems {
    final normalized = searchQuery.trim().toLowerCase();
    return items
        .where((item) {
          final matchesCategory =
              activeCategory == null || item.category == activeCategory;
          final matchesSearch = normalized.isEmpty ||
              item.sku.toLowerCase().contains(normalized) ||
              item.name.toLowerCase().contains(normalized) ||
              item.unit.toLowerCase().contains(normalized);
          return matchesCategory && matchesSearch;
        })
        .toList(growable: false);
  }

  CatalogState copyWith({
    CatalogTab? activeTab,
    List<CatalogItemEntity>? items,
    Object? activeCategory = _unset,
    String? searchQuery,
    Object? profile = _unset,
    bool? isLoading,
    bool? isSavingItem,
    bool? isSavingProfile,
    Object? lastSavedItemId = _unset,
    Object? feedbackMessage = _unset,
    Object? error = _unset,
  }) {
    return CatalogState(
      activeTab: activeTab ?? this.activeTab,
      items: items ?? this.items,
      activeCategory: identical(activeCategory, _unset)
          ? this.activeCategory
          : activeCategory as QuoteLineItemCategory?,
      searchQuery: searchQuery ?? this.searchQuery,
      profile: identical(profile, _unset)
          ? this.profile
          : profile as BusinessProfileEntity?,
      isLoading: isLoading ?? this.isLoading,
      isSavingItem: isSavingItem ?? this.isSavingItem,
      isSavingProfile: isSavingProfile ?? this.isSavingProfile,
      lastSavedItemId: identical(lastSavedItemId, _unset)
          ? this.lastSavedItemId
          : lastSavedItemId as String?,
      feedbackMessage: identical(feedbackMessage, _unset)
          ? this.feedbackMessage
          : feedbackMessage as String?,
      error: identical(error, _unset) ? this.error : error as CatalogError?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    activeTab,
    items,
    activeCategory,
    searchQuery,
    profile,
    isLoading,
    isSavingItem,
    isSavingProfile,
    lastSavedItemId,
    feedbackMessage,
    error,
  ];
}
