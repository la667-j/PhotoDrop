import 'package:equatable/equatable.dart';
import '../../../data/models/transfer_batch.dart';

export '../../../data/models/transfer_batch.dart' show TransferStatus;

/// 传输状态类
class TransferState extends Equatable {
  final TransferStatus status;
  final TransferBatch? batch;
  final int currentFileIndex;
  final double progress;
  final String speed;
  final String? errorMessage;

  const TransferState({
    this.status = TransferStatus.idle,
    this.batch,
    this.currentFileIndex = 0,
    this.progress = 0,
    this.speed = '-',
    this.errorMessage,
  });

  /// 是否空闲
  bool get isIdle => status == TransferStatus.idle;

  /// 是否正在传输
  bool get isTransferring => status == TransferStatus.transferring;

  /// 是否已完成
  bool get isCompleted => status == TransferStatus.completed;

  /// 是否失败
  bool get isFailed => status == TransferStatus.failed;

  /// 是否已取消
  bool get isCancelled => status == TransferStatus.cancelled;

  /// 当前文件名
  String get currentFileName {
    if (batch == null || currentFileIndex >= batch!.photos.length) {
      return '';
    }
    return batch!.photos[currentFileIndex].fileName;
  }

  /// 当前文件序号
  String get fileCountText {
    if (batch == null) return '0/0';
    return '${currentFileIndex + 1}/${batch!.photos.length}';
  }

  TransferState copyWith({
    TransferStatus? status,
    TransferBatch? batch,
    int? currentFileIndex,
    double? progress,
    String? speed,
    String? errorMessage,
  }) {
    return TransferState(
      status: status ?? this.status,
      batch: batch ?? this.batch,
      currentFileIndex: currentFileIndex ?? this.currentFileIndex,
      progress: progress ?? this.progress,
      speed: speed ?? this.speed,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        batch,
        currentFileIndex,
        progress,
        speed,
        errorMessage,
      ];

  @override
  String toString() =>
      'TransferState(status: $status, progress: $progress%)';
}
