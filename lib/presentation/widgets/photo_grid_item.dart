import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import '../../data/models/photo_model.dart';

/// 照片网格项
class PhotoGridItem extends StatelessWidget {
  final PhotoModel photo;
  final bool isSelected;
  final VoidCallback onTap;

  const PhotoGridItem({
    super.key,
    required this.photo,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 缩略图
          if (photo.assetEntity != null)
            Image(
              image: AssetEntityImageProvider(
                photo.assetEntity!,
                isOriginal: false,
                thumbnailSize: const ThumbnailSize.square(300),
              ),
              fit: BoxFit.cover,
            )
          else
            Container(
              color: Colors.grey[300],
              child: const Icon(Icons.image),
            ),

          // 选中遮罩
          if (isSelected)
            Container(
              color: const Color(0xFF667EEA).withValues(alpha: 0.3),
            ),

          // 选中标记
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF667EEA) : Colors.white54,
                shape: BoxShape.circle,
                border: isSelected
                    ? null
                    : Border.all(color: Colors.white, width: 2),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),

          // 视频标记（如果是视频）
          if (photo.mimeType.startsWith('video/'))
            const Positioned(
              bottom: 8,
              left: 8,
              child: Icon(
                Icons.videocam,
                color: Colors.white,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}
