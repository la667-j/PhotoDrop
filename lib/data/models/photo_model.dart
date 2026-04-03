import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:photo_manager/photo_manager.dart';

/// 照片数据模型
class PhotoModel extends Equatable {
  /// 唯一标识符（Asset ID）
  final String id;

  /// 文件名
  final String fileName;

  /// 文件路径（本地路径）
  final String? path;

  /// 文件大小（字节）
  final int size;

  /// 宽度
  final int width;

  /// 高度
  final int height;

  /// MIME 类型
  final String mimeType;

  /// 创建时间
  final DateTime createDateTime;

  /// 缩略图数据（可选）
  final Uint8List? thumbnailData;

  /// 原始 AssetEntity（用于后续操作）
  final AssetEntity? assetEntity;

  const PhotoModel({
    required this.id,
    required this.fileName,
    this.path,
    required this.size,
    required this.width,
    required this.height,
    required this.mimeType,
    required this.createDateTime,
    this.thumbnailData,
    this.assetEntity,
  });

  /// 从 AssetEntity 创建
  static Future<PhotoModel?> fromAssetEntity(AssetEntity entity) async {
    try {
      final file = await entity.file;
      if (file == null) return null;

      // 获取文件大小
      final fileStat = await file.stat();
      final fileSize = fileStat.size;

      return PhotoModel(
        id: entity.id,
        fileName: await entity.titleAsync,
        path: file.path,
        size: fileSize,
        width: entity.width,
        height: entity.height,
        mimeType: entity.mimeType ?? 'image/jpeg', // ignore: dead_null_aware_expression
        createDateTime: entity.createDateTime ?? DateTime.now(), // ignore: dead_null_aware_expression
        assetEntity: entity,
      );
    } catch (e) {
      return null;
    }
  }

  /// 创建副本并更新字段
  PhotoModel copyWith({
    String? id,
    String? fileName,
    String? path,
    int? size,
    int? width,
    int? height,
    String? mimeType,
    DateTime? createDateTime,
    Uint8List? thumbnailData,
    AssetEntity? assetEntity,
  }) {
    return PhotoModel(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      path: path ?? this.path,
      size: size ?? this.size,
      width: width ?? this.width,
      height: height ?? this.height,
      mimeType: mimeType ?? this.mimeType,
      createDateTime: createDateTime ?? this.createDateTime,
      thumbnailData: thumbnailData ?? this.thumbnailData,
      assetEntity: assetEntity ?? this.assetEntity,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'size': size,
      'width': width,
      'height': height,
      'mimeType': mimeType,
      'createDateTime': createDateTime.toIso8601String(),
    };
  }

  /// 从 JSON 创建
  factory PhotoModel.fromJson(Map<String, dynamic> json) {
    return PhotoModel(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      size: json['size'] as int,
      width: json['width'] as int,
      height: json['height'] as int,
      mimeType: json['mimeType'] as String,
      createDateTime: DateTime.parse(json['createDateTime'] as String),
    );
  }

  /// 获取宽高比
  double get aspectRatio => width > 0 ? width / height : 1.0;

  /// 是否为横屏照片
  bool get isLandscape => width > height;

  /// 获取文件扩展名
  String get extension {
    final parts = fileName.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  @override
  List<Object?> get props => [
        id,
        fileName,
        path,
        size,
        width,
        height,
        mimeType,
        createDateTime,
      ];

  @override
  String toString() => 'PhotoModel(id: $id, fileName: $fileName, size: $size)';
}
