import 'package:equatable/equatable.dart';
import 'photo_model.dart';

/// 传输状态
enum TransferStatus {
  idle,
  preparing,
  waitingForAccept,
  transferring,
  completed,
  failed,
  cancelled,
}

/// 传输批次模型
class TransferBatch extends Equatable {
  /// 批次唯一 ID
  final String batchId;

  /// 照片列表
  final List<PhotoModel> photos;

  /// 传输状态
  final TransferStatus status;

  /// 创建时间
  final DateTime createdAt;

  /// 开始传输时间
  final DateTime? startedAt;

  /// 完成时间
  final DateTime? completedAt;

  /// 当前传输索引
  final int currentIndex;

  /// 错误信息
  final String? errorMessage;

  const TransferBatch({
    required this.batchId,
    required this.photos,
    this.status = TransferStatus.idle,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.currentIndex = 0,
    this.errorMessage,
  });

  /// 总文件数
  int get totalCount => photos.length;

  /// 总大小（字节）
  int get totalSize => photos.fold(0, (sum, photo) => sum + photo.size);

  /// 是否已完成
  bool get isCompleted => status == TransferStatus.completed;

  /// 是否正在传输
  bool get isTransferring => status == TransferStatus.transferring;

  /// 是否失败
  bool get isFailed => status == TransferStatus.failed;

  /// 当前传输的照片
  PhotoModel? get currentPhoto {
    if (currentIndex >= 0 && currentIndex < photos.length) {
      return photos[currentIndex];
    }
    return null;
  }

  /// 已完成数量
  int get completedCount =>
      status == TransferStatus.completed ? photos.length : currentIndex;

  /// 创建副本并更新字段
  TransferBatch copyWith({
    String? batchId,
    List<PhotoModel>? photos,
    TransferStatus? status,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? completedAt,
    int? currentIndex,
    String? errorMessage,
  }) {
    return TransferBatch(
      batchId: batchId ?? this.batchId,
      photos: photos ?? this.photos,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      currentIndex: currentIndex ?? this.currentIndex,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'batchId': batchId,
      'photos': photos.map((p) => p.toJson()).toList(),
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'currentIndex': currentIndex,
      'errorMessage': errorMessage,
    };
  }

  /// 从 JSON 创建
  factory TransferBatch.fromJson(Map<String, dynamic> json) {
    return TransferBatch(
      batchId: json['batchId'] as String,
      photos: (json['photos'] as List)
          .map((p) => PhotoModel.fromJson(p as Map<String, dynamic>))
          .toList(),
      status: TransferStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TransferStatus.idle,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      currentIndex: json['currentIndex'] as int? ?? 0,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        batchId,
        photos,
        status,
        createdAt,
        startedAt,
        completedAt,
        currentIndex,
        errorMessage,
      ];

  @override
  String toString() =>
      'TransferBatch(batchId: $batchId, status: $status, count: $totalCount)';
}
