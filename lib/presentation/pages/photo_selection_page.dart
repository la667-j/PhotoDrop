import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/utils/file_utils.dart';
import '../../data/models/photo_model.dart';
import '../../data/repositories/photo_repository.dart';
import '../blocs/connection/connection_bloc.dart';
import '../blocs/photo_selection/photo_selection_bloc.dart';
import '../widgets/photo_grid_item.dart';
import 'transfer_progress_page.dart';

/// 照片选择页面
class PhotoSelectionPage extends StatelessWidget {
  const PhotoSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PhotoSelectionBloc(
        photoRepository: PhotoRepositoryImpl(),
      )..add(const PhotoSelectionInitialize()),
      child: const PhotoSelectionView(),
    );
  }
}

class PhotoSelectionView extends StatefulWidget {
  const PhotoSelectionView({super.key});

  @override
  State<PhotoSelectionView> createState() => _PhotoSelectionViewState();
}

class _PhotoSelectionViewState extends State<PhotoSelectionView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<PhotoSelectionBloc>().add(const PhotoSelectionLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.selectPhotosTitle),
        actions: [
          BlocBuilder<PhotoSelectionBloc, PhotoSelectionState>(
            builder: (context, state) {
              if (state.selectedCount == 0) return const SizedBox.shrink();
              return TextButton(
                onPressed: () {
                  context.read<PhotoSelectionBloc>().add(
                    const PhotoSelectionClear(),
                  );
                },
                child: Text(AppLocalizations.of(context)!.clear),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<PhotoSelectionBloc, PhotoSelectionState>(
        builder: (context, state) {
          switch (state.status) {
            case PhotoSelectionStatus.initial:
            case PhotoSelectionStatus.loading:
              return const Center(child: CircularProgressIndicator());

            case PhotoSelectionStatus.permissionDenied:
              return _buildPermissionDenied(context);

            case PhotoSelectionStatus.error:
              return _buildError(context, state.errorMessage);

            case PhotoSelectionStatus.loaded:
              if (state.photos.isEmpty) {
                return const Center(child: Text('相册中没有照片'));
              }
              return _buildPhotoGrid(context, state);
          }
        },
      ),
      bottomNavigationBar: const SelectedPhotosBar(),
    );
  }

  Widget _buildPermissionDenied(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text('需要访问相册权限'),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              await PhotoManager.openSetting();
            },
            child: const Text('前往设置'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String? error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(error ?? '加载失败'),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              context.read<PhotoSelectionBloc>().add(
                const PhotoSelectionLoadPhotos(),
              );
            },
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGrid(BuildContext context, PhotoSelectionState state) {
    return Stack(
      children: [
        GridView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(4),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: state.photos.length + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= state.photos.length) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }

            final photo = state.photos[index];
            final isSelected = state.isSelected(photo.id);

            return PhotoGridItem(
              photo: photo,
              isSelected: isSelected,
              onTap: () {
                context.read<PhotoSelectionBloc>().add(
                  PhotoSelectionToggle(photo.id),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

/// 已选照片底部栏
class SelectedPhotosBar extends StatelessWidget {
  const SelectedPhotosBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PhotoSelectionBloc, PhotoSelectionState>(
      builder: (context, state) {
        if (state.selectedCount == 0) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 已选数量和大小
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.selectedCount(state.selectedCount),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      FileUtils.formatFileSize(state.totalSize),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 已选照片预览
                SizedBox(
                  height: 60,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.selectedPhotos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final photo = state.selectedPhotos[index];
                      return _buildSelectedThumbnail(context, photo);
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // 发送按钮
                ElevatedButton.icon(
                  onPressed: () {
                    final selectedPhotos = state.selectedPhotos;
                    // 获取选中的设备 ID
                    final connectionState = context.read<ConnectionBloc>().state;
                    final selectedDeviceId = connectionState.selectedDeviceId;

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TransferProgressPage(
                          photos: selectedPhotos,
                          targetDeviceId: selectedDeviceId,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send),
                  label: Text(AppLocalizations.of(context)!.send),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF667EEA),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectedThumbnail(BuildContext context, PhotoModel photo) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 60,
            height: 60,
            child: photo.assetEntity != null
                ? Image(
                    image: AssetEntityImageProvider(
                      photo.assetEntity!,
                      isOriginal: false,
                      thumbnailSize: const ThumbnailSize.square(100),
                    ),
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.image),
                  ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: () {
              context.read<PhotoSelectionBloc>().add(
                PhotoSelectionRemove(photo.id),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
