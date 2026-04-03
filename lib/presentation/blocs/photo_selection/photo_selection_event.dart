part of 'photo_selection_bloc.dart';

/// 照片选择事件
abstract class PhotoSelectionEvent extends Equatable {
  const PhotoSelectionEvent();

  @override
  List<Object?> get props => [];
}

/// 初始化
class PhotoSelectionInitialize extends PhotoSelectionEvent {
  const PhotoSelectionInitialize();
}

/// 加载照片
class PhotoSelectionLoadPhotos extends PhotoSelectionEvent {
  const PhotoSelectionLoadPhotos();
}

/// 加载更多
class PhotoSelectionLoadMore extends PhotoSelectionEvent {
  const PhotoSelectionLoadMore();
}

/// 切换选择
class PhotoSelectionToggle extends PhotoSelectionEvent {
  final String photoId;

  const PhotoSelectionToggle(this.photoId);

  @override
  List<Object?> get props => [photoId];
}

/// 移除选择
class PhotoSelectionRemove extends PhotoSelectionEvent {
  final String photoId;

  const PhotoSelectionRemove(this.photoId);

  @override
  List<Object?> get props => [photoId];
}

/// 清除选择
class PhotoSelectionClear extends PhotoSelectionEvent {
  const PhotoSelectionClear();
}

/// 全选
class PhotoSelectionSelectAll extends PhotoSelectionEvent {
  const PhotoSelectionSelectAll();
}
