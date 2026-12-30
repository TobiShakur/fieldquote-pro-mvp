import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../domain/entities/business_profile_entity.dart';
import '../../domain/entities/catalog_item_entity.dart';
import '../../domain/errors/catalog_error.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'catalog_actions.dart';
import 'catalog_state.dart';

/// Pure-Dart BLoC managing pricebook items and contractor business profile.
final class CatalogBloc extends Bloc<CatalogAction, CatalogState> {
  CatalogBloc({
    required this._repository,
    bool subscribeToChanges = true,
  }) : super(const CatalogState()) {
    on<LoadCatalogAction>(_onLoadCatalog);
    on<CatalogExternalChangeAction>(_onExternalChange);
    on<SelectCatalogTabAction>(_onSelectTab);
    on<SelectCatalogCategoryAction>(_onSelectCategory);
    on<UpdateCatalogSearchAction>(_onSearch);
    on<SaveCatalogItemAction>(_onSaveItem);
    on<DeleteCatalogItemAction>(_onDeleteItem);
    on<SaveBusinessProfileAction>(_onSaveProfile);
    on<ClearCatalogErrorAction>(_onClearError);
    on<ClearCatalogToastAction>(_onClearToast);

    if (subscribeToChanges) {
      _changesSub = _repository.watchChanges().listen((_) {
        if (!isClosed) {
          add(const CatalogExternalChangeAction());
        }
      });
    }
  }

  final CatalogRepository _repository;
  StreamSubscription<void>? _changesSub;
  bool _isDeletingItem = false;

  Future<void> _onLoadCatalog(
    LoadCatalogAction event,
    Emitter<CatalogState> emit,
  ) async {
    if (state.items.isEmpty && state.profile == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        _repository.fetchItems(),
        _repository.fetchProfile(),
      ]);
      emit(
        state.copyWith(
          items: results[0] as List<CatalogItemEntity>,
          profile: results[1] as BusinessProfileEntity,
          isLoading: false,
          error: null,
        ),
      );
    } on CatalogError catch (error) {
      emit(state.copyWith(isLoading: false, error: error));
    } on Object {
      emit(
        state.copyWith(
          isLoading: false,
          error: const CatalogUnexpectedError('load_failed'),
        ),
      );
    }
  }

  Future<void> _onExternalChange(
    CatalogExternalChangeAction event,
    Emitter<CatalogState> emit,
  ) async {
    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        _repository.fetchItems(),
        _repository.fetchProfile(),
      ]);
      emit(
        state.copyWith(
          items: results[0] as List<CatalogItemEntity>,
          profile: results[1] as BusinessProfileEntity,
          isLoading: false,
        ),
      );
    } on CatalogError catch (error) {
      emit(state.copyWith(error: error));
    } on Object {
      emit(
        state.copyWith(error: const CatalogUnexpectedError('refresh_failed')),
      );
    }
  }

  void _onSelectTab(
    SelectCatalogTabAction event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(activeTab: event.tab));
  }

  void _onSelectCategory(
    SelectCatalogCategoryAction event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(activeCategory: event.category));
  }

  void _onSearch(
    UpdateCatalogSearchAction event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onSaveItem(
    SaveCatalogItemAction event,
    Emitter<CatalogState> emit,
  ) async {
    if (state.isSavingItem) return;
    emit(
      state.copyWith(isSavingItem: true, lastSavedItemId: null, error: null),
    );
    try {
      final saved = await _repository.saveItem(event.item);
      final items = await _repository.fetchItems();
      emit(
        state.copyWith(
          items: items,
          isSavingItem: false,
          lastSavedItemId: saved.id,
          feedbackMessage: 'Saved ${saved.sku}.',
          error: null,
        ),
      );
    } on CatalogError catch (error) {
      emit(state.copyWith(isSavingItem: false, error: error));
    } on Object {
      emit(
        state.copyWith(
          isSavingItem: false,
          error: const CatalogUnexpectedError('save_item_failed'),
        ),
      );
    }
  }

  Future<void> _onDeleteItem(
    DeleteCatalogItemAction event,
    Emitter<CatalogState> emit,
  ) async {
    if (_isDeletingItem) return;
    _isDeletingItem = true;
    try {
      await _repository.deleteItem(event.itemId);
      final items = await _repository.fetchItems();
      emit(
        state.copyWith(
          items: items,
          feedbackMessage: 'Pricebook item removed.',
          error: null,
        ),
      );
    } on CatalogError catch (error) {
      emit(state.copyWith(error: error));
    } on Object {
      emit(
        state.copyWith(
          error: const CatalogUnexpectedError('delete_item_failed'),
        ),
      );
    } finally {
      _isDeletingItem = false;
    }
  }

  Future<void> _onSaveProfile(
    SaveBusinessProfileAction event,
    Emitter<CatalogState> emit,
  ) async {
    if (state.isSavingProfile) return;
    emit(state.copyWith(isSavingProfile: true, error: null));
    try {
      final saved = await _repository.saveProfile(event.profile);
      emit(
        state.copyWith(
          profile: saved,
          isSavingProfile: false,
          feedbackMessage: 'Business profile saved. Future PDFs updated.',
          error: null,
        ),
      );
    } on CatalogError catch (error) {
      emit(state.copyWith(isSavingProfile: false, error: error));
    } on Object {
      emit(
        state.copyWith(
          isSavingProfile: false,
          error: const CatalogUnexpectedError('save_profile_failed'),
        ),
      );
    }
  }

  void _onClearError(
    ClearCatalogErrorAction event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(error: null));
  }

  void _onClearToast(
    ClearCatalogToastAction event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(feedbackMessage: null, lastSavedItemId: null));
  }

  @override
  Future<void> close() async {
    await _changesSub?.cancel();
    return super.close();
  }
}
