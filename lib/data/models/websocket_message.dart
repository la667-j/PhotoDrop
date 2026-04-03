import 'package:equatable/equatable.dart';

/// WebSocket 消息模型
class WebSocketMessage extends Equatable {
  /// 消息类型
  final String type;

  /// 消息数据
  final Map<String, dynamic> data;

  /// 时间戳
  final DateTime timestamp;

  const WebSocketMessage({
    required this.type,
    required this.data,
    required this.timestamp,
  });

  /// 创建设备连接消息
  factory WebSocketMessage.deviceConnected({
    required String userAgent,
  }) {
    return WebSocketMessage(
      type: 'device_connected',
      data: {'userAgent': userAgent},
      timestamp: DateTime.now(),
    );
  }

  /// 创建设备断开消息
  factory WebSocketMessage.deviceDisconnected({
    String? reason,
  }) {
    return WebSocketMessage(
      type: 'device_disconnected',
      data: {'reason': reason ?? '未知原因'},
      timestamp: DateTime.now(),
    );
  }

  /// 创建语言变更消息
  factory WebSocketMessage.languageChanged({
    required String language,
  }) {
    return WebSocketMessage(
      type: 'language_changed',
      data: {'language': language},
      timestamp: DateTime.now(),
    );
  }

  /// 创建传输准备消息
  factory WebSocketMessage.transferReady({
    required String batchId,
    required int count,
    required int totalSize,
    required List<String> fileNames,
    required List<String> fileIds,
  }) {
    return WebSocketMessage(
      type: 'transfer_ready',
      data: {
        'batchId': batchId,
        'count': count,
        'totalSize': totalSize,
        'fileNames': fileNames,
        'fileIds': fileIds,
      },
      timestamp: DateTime.now(),
    );
  }

  /// 创建传输接受消息
  factory WebSocketMessage.transferAccept({
    required String batchId,
  }) {
    return WebSocketMessage(
      type: 'transfer_accept',
      data: {'batchId': batchId},
      timestamp: DateTime.now(),
    );
  }

  /// 创建传输拒绝消息
  factory WebSocketMessage.transferReject({
    required String batchId,
    required String reason,
  }) {
    return WebSocketMessage(
      type: 'transfer_reject',
      data: {
        'batchId': batchId,
        'reason': reason,
      },
      timestamp: DateTime.now(),
    );
  }

  /// 创建进度消息
  factory WebSocketMessage.progress({
    required String batchId,
    required String currentFile,
    required int currentIndex,
    required int total,
    required double percent,
    required String speed,
  }) {
    return WebSocketMessage(
      type: 'progress',
      data: {
        'batchId': batchId,
        'currentFile': currentFile,
        'currentIndex': currentIndex,
        'total': total,
        'percent': percent,
        'speed': speed,
      },
      timestamp: DateTime.now(),
    );
  }

  /// 创建传输完成消息
  factory WebSocketMessage.transferComplete({
    required String batchId,
    required String status,
    String? message,
  }) {
    return WebSocketMessage(
      type: 'transfer_complete',
      data: {
        'batchId': batchId,
        'status': status,
        'message': message,
      },
      timestamp: DateTime.now(),
    );
  }

  /// 创建错误消息
  factory WebSocketMessage.error({
    required String code,
    required String message,
    Map<String, dynamic>? extra,
  }) {
    return WebSocketMessage(
      type: 'error',
      data: {
        'code': code,
        'message': message,
        ...?extra,
      },
      timestamp: DateTime.now(),
    );
  }

  /// 创建心跳消息
  factory WebSocketMessage.keepAlive() {
    return WebSocketMessage(
      type: 'keep_alive',
      data: const {},
      timestamp: DateTime.now(),
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// 从 JSON 创建
  factory WebSocketMessage.fromJson(Map<String, dynamic> json) {
    return WebSocketMessage(
      type: json['type'] as String,
      data: json['data'] as Map<String, dynamic>? ?? {},
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  /// 获取批次 ID（如果存在）
  String? get batchId => data['batchId'] as String?;

  /// 获取错误代码（如果是错误消息）
  String? get errorCode => data['code'] as String?;

  /// 获取错误消息（如果是错误消息）
  String? get errorMessage => data['message'] as String?;

  @override
  List<Object?> get props => [type, data, timestamp];

  @override
  String toString() => 'WebSocketMessage(type: $type, timestamp: $timestamp)';
}
