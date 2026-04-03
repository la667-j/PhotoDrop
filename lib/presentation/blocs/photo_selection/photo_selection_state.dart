part of 'photo_selection_bloc.dart';

/// 照片选择状态
enum PhotoSelectionStatus {
  initial,
  loading,
  loaded,
  permissionDenied,
  error,
}

/// 照片选择状态类
class PhotoSelectionState extends Equatable {
  final PhotoSelectionStatus status;
  final List<PhotoModel> photos;
  final Set<String> selectedIds;
  final List<PhotoModel> selectedPhotos;
  final bool hasMore;
  final int currentPage;
  final bool isLoadingMore;
  final String? errorMessage;

  const PhotoSelectionState({
    this.status = PhotoSelectionStatus.initial,
    this.photos = const [],
    this.selectedIds = const {},
    this.selectedPhotos = const [],
    this.hasMore = true,
    this.currentPage = 0,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  /// 已选择数量
  int get selectedCount => selectedIds.length;

  /// 是否已选择
  bool isSelected(String photoId) => selectedIds.contains(photoId);

  /// 总大小
  int get totalSize => selectedPhotos.fold(0, (sum, p) => sum + p.size);

  PhotoSelectionState copyWith({
    PhotoSelectionStatus? status,
    List<PhotoModel>? photos,
    Set<String>? selectedIds,
    List<PhotoModel>? selectedPhotos,
    bool? hasMore,
    int? currentPage,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return PhotoSelectionState(
      status: status ?? this.status,
      photos: photos ?? this.photos,
      selectedIds: selectedIds ?? this.selectedIds,
      selectedPhotos: selectedPhotos ?? this.selectedPhotos,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        photos,
        selectedIds,
        selectedPhotos,
        hasMore,
        currentPage,
        isLoadingMore,
        errorMessage,
      ];

  @override
  String toString() =>
      'PhotoSelectionState(status: $status, selected: $selectedCount)';
}
