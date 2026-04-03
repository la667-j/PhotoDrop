import 'dart:typed_data';
import 'package:photo_manager/photo_manager.dart';
import '../models/photo_model.dart';

/// 照片仓库接口
abstract class PhotoRepository {
  /// 获取照片列表
  Future<List<PhotoModel>> getPhotos({
    int page = 0,
    int pageSize = 50,
  });

  /// 根据 ID 获取照片
  Future<PhotoModel?> getPhotoById(String id);

  /// 获取缩略图
  Future<Uint8List?> getThumbnail(
    String id, {
    int size = 200,
  });

  /// 获取原图数据
  Future<Uint8List?> getOriginalImage(String id);

  /// 获取原图文件路径
  Future<String?> getOriginalFilePath(String id);

  /// 检查权限
  Future<PermissionState> checkPermission();

  /// 请求权限
  Future<PermissionState> requestPermission();

  /// 打开有限选择器（iOS 14+）
  Future<void> presentLimitedLibraryPicker();
}

/// 照片仓库实现
class PhotoRepositoryImpl implements PhotoRepository {
  @override
  Future<List<PhotoModel>> getPhotos({
    int page = 0,
    int pageSize = 50,
  }) async {
    try {
      // 获取相册路径列表
      final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        filterOption: FilterOptionGroup(
          createTimeCond: DateTimeCond(
            min: DateTime(2000),
            max: DateTime.now(),
          ),
          orders: [
            const OrderOption(
              type: OrderOptionType.createDate,
              asc: false,
            ),
          ],
        ),
      );

      if (paths.isEmpty) {
        return [];
      }

      // 获取所有照片（从最近相册）
      final recentPath = paths.first;
      final totalCount = await recentPath.assetCountAsync;

      if (totalCount == 0) {
        return [];
      }

      // 分页获取
      final start = page * pageSize;
      final end = (start + pageSize).clamp(0, totalCount);

      if (start >= totalCount) {
        return [];
      }

      final assets = await recentPath.getAssetListRange(
        start: start,
        end: end,
      );

      // 转换为 PhotoModel
      final photos = <PhotoModel>[];
      for (final asset in assets) {
        final photo = await PhotoModel.fromAssetEntity(asset);
        if (photo != null) {
          photos.add(photo);
        }
      }

      return photos;
    } catch (e) {
      throw Exception('获取照片失败: $e');
    }
  }

  @override
  Future<PhotoModel?> getPhotoById(String id) async {
    try {
      final asset = await AssetEntity.fromId(id);
      if (asset == null) return null;

      return await PhotoModel.fromAssetEntity(asset);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Uint8List?> getThumbnail(
    String id, {
    int size = 200,
  }) async {
    try {
      final asset = await AssetEntity.fromId(id);
      if (asset == null) return null;

      final data = await asset.thumbnailDataWithSize(
        ThumbnailSize(size, size),
        quality: 80,
      );

      return data;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Uint8List?> getOriginalImage(String id) async {
    try {
      final asset = await AssetEntity.fromId(id);
      if (asset == null) return null;

      final file = await asset.originFile;
      if (file == null) return null;

      return await file.readAsBytes();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<String?> getOriginalFilePath(String id) async {
    try {
      final asset = await AssetEntity.fromId(id);
      if (asset == null) return null;

      final file = await asset.originFile;
      return file?.path;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<PermissionState> checkPermission() async {
    return await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        androidPermission: AndroidPermission(
          type: RequestType.image,
          mediaLocation: true,
        ),
      ),
    );
  }

  @override
  Future<PermissionState> requestPermission() async {
    final state = await PhotoManager.requestPermissionExtend();
    return state;
  }

  @override
  Future<void> presentLimitedLibraryPicker() async {
    // iOS 14+ 有限访问模式选择器
    // 此方法在 iOS 上显示有限照片选择器
    try {
      await PhotoManager.openSetting();
    } catch (e) {
      // 如果方法不存在则忽略
    }
  }
}
