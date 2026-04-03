import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/models/transfer_batch.dart';
import '../../../data/models/websocket_message.dart';
import '../../../data/services/http_server_service.dart';
import '../../../data/services/websocket_service.dart';

import 'transfer_event.dart';
import 'transfer_state.dart';

const _uuid = Uuid();

/// 传输 BLoC
class TransferBloc extends Bloc<TransferEvent, TransferState> {
  final HttpServerService _httpServer;
  final WebSocketService _webSocket;

  StreamSubscription? _messageSubscription;
  Timer? _progressTimer;

  TransferBatch? _currentBatch;
  int _transferredBytes = 0;
  DateTime? _transferStartTime;

  TransferBloc({
    required HttpServerService httpServer,
    required WebSocketService webSocket,
  })  : _httpServer = httpServer,
        _webSocket = webSocket,
        super(const TransferState()) {
    on<TransferInitialize>(_onInitialize);
    on<TransferStart>(_onStart);
    on<TransferProgressUpdate>(_onProgressUpdate);
    on<TransferWebSocketMessage>(_onWebSocketMessage);
    on<TransferComplete>(_onComplete);
    on<TransferCancel>(_onCancel);
    on<TransferReset>(_onReset);
  }

  /// 初始化
  void _onInitialize(
    TransferInitialize event,
    Emitter<TransferState> emit,
  ) {
    // 订阅 WebSocket 消息
    _messageSubscription = _webSocket.messageStream.listen((message) {
      add(TransferWebSocketMessage(message));
    });

    emit(const TransferState());
  }

  /// 开始传输
  Future<void> _onStart(
    TransferStart event,
    Emitter<TransferState> emit,
  ) async {
    if (event.photos.isEmpty) return;

    // 创建批次
    final batchId = _uuid.v4();
    _currentBatch = TransferBatch(
      batchId: batchId,
      photos: event.photos,
      status: TransferStatus.preparing,
      createdAt: DateTime.now(),
    );

    _transferredBytes = 0;

    emit(TransferState(
      status: TransferStatus.preparing,
      batch: _currentBatch,
    ));

    // 注册批次到 HTTP 服务器
    _httpServer.registerBatch(batchId, event.photos);

    // 发送传输准备消息给指定设备
    if (event.targetDeviceId != null) {
      _webSocket.sendTransferReadyToClient(
        clientId: event.targetDeviceId!,
        batchId: batchId,
        count: event.photos.length,
        totalSize: _currentBatch!.totalSize,
        fileNames: event.photos.map((p) => p.fileName).toList(),
        fileIds: event.photos.map((p) => p.id).toList(),
      );
    } else {
      // 如果没有指定设备，广播给所有客户端
      _webSocket.sendTransferReady(
        batchId: batchId,
        count: event.photos.length,
        totalSize: _currentBatch!.totalSize,
        fileNames: event.photos.map((p) => p.fileName).toList(),
        fileIds: event.photos.map((p) => p.id).toList(),
      );
    }

    emit(TransferState(
      status: TransferStatus.waitingForAccept,
      batch: _currentBatch,
    ));
  }

  /// 处理 WebSocket 消息
  void _onWebSocketMessage(
    TransferWebSocketMessage event,
    Emitter<TransferState> emit,
  ) {
    final message = event.message;

    switch (message.type) {
      case WebSocketMessageTypes.transferAccept:
        _handleTransferAccept(message, emit);
        break;
      case WebSocketMessageTypes.transferReject:
        _handleTransferReject(message, emit);
        break;
    }
  }

  /// 处理接受传输
  void _handleTransferAccept(
    WebSocketMessage message,
    Emitter<TransferState> emit,
  ) {
    if (_currentBatch == null) return;

    _currentBatch = _currentBatch!.copyWith(
      status: TransferStatus.transferring,
      startedAt: DateTime.now(),
    );

    _transferStartTime = DateTime.now();
    _transferredBytes = 0;

    emit(TransferState(
      status: TransferStatus.transferring,
      batch: _currentBatch,
      currentFileIndex: 0,
      progress: 0,
    ));

    // 开始模拟进度更新（实际进度由客户端下载触发）
    _startProgressSimulation();
  }

  /// 处理拒绝传输
  void _handleTransferReject(
    WebSocketMessage message,
    Emitter<TransferState> emit,
  ) {
    if (_currentBatch == null) return;

    _currentBatch = _currentBatch!.copyWith(
      status: TransferStatus.failed,
      errorMessage: message.data['reason'] as String? ?? '传输被拒绝',
    );

    emit(TransferState(
      status: TransferStatus.failed,
      batch: _currentBatch,
      errorMessage: _currentBatch!.errorMessage,
    ));
  }

  /// 更新进度
  void _onProgressUpdate(
    TransferProgressUpdate event,
    Emitter<TransferState> emit,
  ) {
    if (_currentBatch == null) return;

    final total = _currentBatch!.totalSize;
    final progress = FileUtils.calculateProgress(event.transferredBytes, total);
    final speed = _calculateSpeed();

    emit(TransferState(
      status: TransferStatus.transferring,
      batch: _currentBatch,
      currentFileIndex: event.currentFileIndex,
      progress: progress,
      speed: speed,
    ));

    // 发送进度消息给客户端
    final currentPhoto = _currentBatch!.photos[event.currentFileIndex];
    _webSocket.sendProgress(
      batchId: _currentBatch!.batchId,
      currentFile: currentPhoto.fileName,
      currentIndex: event.currentFileIndex + 1,
      total: _currentBatch!.photos.length,
      percent: progress,
      speed: speed,
    );

    // 检查是否完成
    if (event.transferredBytes >= total) {
      add(const TransferComplete());
    }
  }

  /// 计算传输速度
  String _calculateSpeed() {
    if (_transferStartTime == null) return '-';

    final elapsed = DateTime.now().difference(_transferStartTime!);
    if (elapsed.inSeconds == 0) return '-';

    final bytesPerSecond = _transferredBytes / elapsed.inSeconds;
    return FileUtils.formatSpeed(bytesPerSecond);
  }

  /// 开始进度模拟
  void _startProgressSimulation() {
    _progressTimer?.cancel();

    int currentIndex = 0;

    _progressTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (timer) {
        if (_currentBatch == null || currentIndex >= _currentBatch!.photos.length) {
          timer.cancel();
          return;
        }

        // 假设每个文件下载完成
        _transferredBytes += _currentBatch!.photos[currentIndex].size;

        add(TransferProgressUpdate(
          currentFileIndex: currentIndex,
          transferredBytes: _transferredBytes,
        ));

        currentIndex++;
      },
    );
  }

  /// 完成传输
  void _onComplete(
    TransferComplete event,
    Emitter<TransferState> emit,
  ) {
    _progressTimer?.cancel();

    if (_currentBatch == null) return;

    _currentBatch = _currentBatch!.copyWith(
      status: TransferStatus.completed,
      completedAt: DateTime.now(),
    );

    emit(TransferState(
      status: TransferStatus.completed,
      batch: _currentBatch,
      progress: 100,
    ));

    // 发送完成消息
    _webSocket.sendTransferComplete(
      batchId: _currentBatch!.batchId,
      status: 'success',
    );
  }

  /// 取消传输
  void _onCancel(
    TransferCancel event,
    Emitter<TransferState> emit,
  ) {
    _progressTimer?.cancel();

    if (_currentBatch != null) {
      _httpServer.unregisterBatch(_currentBatch!.batchId);
    }

    emit(const TransferState(
      status: TransferStatus.cancelled,
    ));
  }

  /// 重置状态
  void _onReset(
    TransferReset event,
    Emitter<TransferState> emit,
  ) {
    _progressTimer?.cancel();

    if (_currentBatch != null) {
      _httpServer.unregisterBatch(_currentBatch!.batchId);
    }

    _currentBatch = null;
    emit(const TransferState());
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    _progressTimer?.cancel();
    return super.close();
  }
}
