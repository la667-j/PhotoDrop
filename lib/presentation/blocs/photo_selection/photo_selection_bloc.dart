import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/photo_model.dart';
import '../../../data/repositories/photo_repository.dart';

part 'photo_selection_event.dart';
part 'photo_selection_state.dart';

/// 照片选择 BLoC
class PhotoSelectionBloc extends Bloc<PhotoSelectionEvent, PhotoSelectionState> {
  final PhotoRepository _photoRepository;

  PhotoSelectionBloc({
    required PhotoRepository photoRepository,
  })  : _photoRepository = photoRepository,
        super(const PhotoSelectionState()) {
    on<PhotoSelectionInitialize>(_onInitialize);
    on<PhotoSelectionLoadPhotos>(_onLoadPhotos);
    on<PhotoSelectionToggle>(_onToggleSelection);
    on<PhotoSelectionRemove>(_onRemoveSelection);
    on<PhotoSelectionClear>(_onClearSelection);
    on<PhotoSelectionSelectAll>(_onSelectAll);
    on<PhotoSelectionLoadMore>(_onLoadMore);
  }

  /// 初始化
  Future<void> _onInitialize(
    PhotoSelectionInitialize event,
    Emitter<PhotoSelectionState> emit,
  ) async {
    emit(state.copyWith(status: PhotoSelectionStatus.loading));

    // 检查权限
    final permission = await _photoRepository.checkPermission();

    if (permission == PermissionState.authorized ||
        permission == PermissionState.limited) {
      add(const PhotoSelectionLoadPhotos());
    } else {
      // 请求权限
      final newPermission = await _photoRepository.requestPermission();
      if (newPermission == PermissionState.authorized ||
          newPermission == PermissionState.limited) {
        add(const PhotoSelectionLoadPhotos());
      } else {
        emit(state.copyWith(
          status: PhotoSelectionStatus.permissionDenied,
          errorMessage: '需要访问相册权限才能选择照片',
        ));
      }
    }
  }

  /// 加载照片
  Future<void> _onLoadPhotos(
    PhotoSelectionLoadPhotos event,
    Emitter<PhotoSelectionState> emit,
  ) async {
    emit(state.copyWith(status: PhotoSelectionStatus.loading));

    try {
      final photos = await _photoRepository.getPhotos(
        page: 0,
        pageSize: AppConstants.photosPageSize,
      );

      emit(state.copyWith(
        status: PhotoSelectionStatus.loaded,
        photos: photos,
        hasMore: photos.length >= AppConstants.photosPageSize,
        currentPage: 0,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PhotoSelectionStatus.error,
        errorMessage: '加载照片失败: $e',
      ));
    }
  }

  /// 加载更多
  Future<void> _onLoadMore(
    PhotoSelectionLoadMore event,
    Emitter<PhotoSelectionState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;

    emit(state.copyWith(isLoadingMore: true));

    try {
      final nextPage = state.currentPage + 1;
      final photos = await _photoRepository.getPhotos(
        page: nextPage,
        pageSize: AppConstants.photosPageSize,
      );

      emit(state.copyWith(
        photos: [...state.photos, ...photos],
        hasMore: photos.length >= AppConstants.photosPageSize,
        currentPage: nextPage,
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  /// 切换选择
  void _onToggleSelection(
    PhotoSelectionToggle event,
    Emitter<PhotoSelectionState> emit,
  ) {
    final currentSelection = Set<String>.from(state.selectedIds);

    if (currentSelection.contains(event.photoId)) {
      currentSelection.remove(event.photoId);
    } else {
      currentSelection.add(event.photoId);
    }

    final selectedPhotos = state.photos
        .where((p) => currentSelection.contains(p.id))
        .toList();

    emit(state.copyWith(
      selectedIds: currentSelection,
      selectedPhotos: selectedPhotos,
    ));
  }

  /// 移除选择
  void _onRemoveSelection(
    PhotoSelectionRemove event,
    Emitter<PhotoSelectionState> emit,
  ) {
    final currentSelection = Set<String>.from(state.selectedIds);
    currentSelection.remove(event.photoId);

    final selectedPhotos = state.photos
        .where((p) => currentSelection.contains(p.id))
        .toList();

    emit(state.copyWith(
      selectedIds: currentSelection,
      selectedPhotos: selectedPhotos,
    ));
  }

  /// 清除选择
  void _onClearSelection(
    PhotoSelectionClear event,
    Emitter<PhotoSelectionState> emit,
  ) {
    emit(state.copyWith(
      selectedIds: {},
      selectedPhotos: [],
    ));
  }

  /// 全选
  void _onSelectAll(
    PhotoSelectionSelectAll event,
    Emitter<PhotoSelectionState> emit,
  ) {
    final allIds = state.photos.map((p) => p.id).toSet();

    emit(state.copyWith(
      selectedIds: allIds,
      selectedPhotos: state.photos,
    ));
  }
}
