import 'package:equatable/equatable.dart';
import '../../../data/models/photo_model.dart';
import '../../../data/models/websocket_message.dart';

/// 传输事件
abstract class TransferEvent extends Equatable {
  const TransferEvent();

  @override
  List<Object?> get props => [];
}

/// 初始化
class TransferInitialize extends TransferEvent {
  const TransferInitialize();
}

/// 开始传输
class TransferStart extends TransferEvent {
  final List<PhotoModel> photos;
  final String? targetDeviceId;

  const TransferStart(this.photos, {this.targetDeviceId});

  @override
  List<Object?> get props => [photos, targetDeviceId];
}

/// 更新进度
class TransferProgressUpdate extends TransferEvent {
  final int currentFileIndex;
  final int transferredBytes;

  const TransferProgressUpdate({
    required this.currentFileIndex,
    required this.transferredBytes,
  });

  @override
  List<Object?> get props => [currentFileIndex, transferredBytes];
}

/// WebSocket 消息
class TransferWebSocketMessage extends TransferEvent {
  final WebSocketMessage message;

  const TransferWebSocketMessage(this.message);

  @override
  List<Object?> get props => [message];
}

/// 完成传输
class TransferComplete extends TransferEvent {
  const TransferComplete();
}

/// 取消传输
class TransferCancel extends TransferEvent {
  const TransferCancel();
}

/// 重置状态
class TransferReset extends TransferEvent {
  const TransferReset();
}
