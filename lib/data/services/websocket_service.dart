import 'dart:async';
import 'dart:convert';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../core/constants/app_constants.dart';
import '../models/websocket_message.dart';

const _uuid = Uuid();

/// WebSocket 客户端连接
class WebSocketClient {
  final String id;
  final WebSocketChannel channel;
  final DateTime connectedAt;
  String? userAgent;
  String? ipAddress;
  bool isAlive;

  WebSocketClient({
    required this.id,
    required this.channel,
    required this.connectedAt,
    this.userAgent,
    this.ipAddress,
    this.isAlive = true,
  });

  /// 用户设置的设备名称
  String? customName;

  /// 获取设备名称（优先使用用户设置的名称）
  String get deviceName {
    // 优先使用用户设置的名称
    if (customName != null && customName!.isNotEmpty) {
      return customName!;
    }

    // 从 UserAgent 自动识别
    if (userAgent == null || userAgent!.isEmpty) {
      return ipAddress != null ? '设备 ($ipAddress)' : '未知设备';
    }
    final ua = userAgent!.toLowerCase();

    // 操作系统检测
    if (ua.contains('windows nt 10')) return 'Windows 10/11';
    if (ua.contains('windows nt 6.3')) return 'Windows 8.1';
    if (ua.contains('windows nt 6.2')) return 'Windows 8';
    if (ua.contains('windows nt 6.1')) return 'Windows 7';
    if (ua.contains('macintosh') || ua.contains('mac os')) return 'Mac 电脑';
    if (ua.contains('linux') && ua.contains('android')) return 'Android 设备';
    if (ua.contains('linux')) return 'Linux 电脑';

    // 浏览器检测
    if (ua.contains('chrome') && !ua.contains('edg')) return 'Chrome 浏览器';
    if (ua.contains('firefox')) return 'Firefox 浏览器';
    if (ua.contains('safari') && !ua.contains('chrome')) return 'Safari 浏览器';
    if (ua.contains('edg')) return 'Edge 浏览器';

    return ipAddress != null ? '设备 ($ipAddress)' : '浏览器';
  }

  /// 获取显示信息
  String get displayInfo {
    final name = deviceName;
    if (ipAddress != null && !name.contains(ipAddress!)) {
      return '$name · $ipAddress';
    }
    return name;
  }
}

/// WebSocket 服务
class WebSocketService {
  final _clients = <WebSocketClient>[];
  final _messageController = StreamController<WebSocketMessage>.broadcast();
  final _connectionController = StreamController<WebSocketClient>.broadcast();
  final _disconnectionController = StreamController<WebSocketClient>.broadcast();

  Timer? _keepAliveTimer;

  /// 消息流
  Stream<WebSocketMessage> get messageStream => _messageController.stream;

  /// 连接流
  Stream<WebSocketClient> get connectionStream => _connectionController.stream;

  /// 断开连接流
  Stream<WebSocketClient> get disconnectionStream => _disconnectionController.stream;

  /// 连接数量
  int get clientCount => _clients.length;

  /// 是否有客户端连接
  bool get hasClients => _clients.isNotEmpty;

  /// 获取已连接客户端列表（不可变副本）
  List<WebSocketClient> get connectedClients => List.unmodifiable(_clients);

  /// 获取处理器
  shelf.Handler get handler {
    return (shelf.Request request) {
      // 提取客户端 IP 地址
      final ipAddress = _extractIpAddress(request);

      // 创建 WebSocket 处理器
      final wsHandler = webSocketHandler((WebSocketChannel channel) {
        _handleConnection(channel, ipAddress);
      });

      return wsHandler(request);
    };
  }

  /// 从请求中提取 IP 地址
  String? _extractIpAddress(shelf.Request request) {
    try {
      // 尝试从请求头获取（反向代理情况）
      final forwarded = request.headers['x-forwarded-for'];
      if (forwarded != null && forwarded.isNotEmpty) {
        return forwarded.split(',').first.trim();
      }

      // 从请求的 remoteAddress 获取
      final context = request.context;
      if (context.containsKey('shelf.io.connection_info')) {
        final connectionInfo = context['shelf.io.connection_info'];
        if (connectionInfo != null) {
          // 动态获取 remoteAddress
          final remoteAddress = (connectionInfo as dynamic).remoteAddress;
          return remoteAddress?.address as String?;
        }
      }

      return null;
    } catch (e) {
      print('提取 IP 地址失败: $e');
      return null;
    }
  }

  /// 初始化
  void initialize() {
    _startKeepAlive();
  }

  /// 关闭服务
  Future<void> dispose() async {
    _keepAliveTimer?.cancel();

    // 关闭所有客户端连接
    for (final client in _clients) {
      await client.channel.sink.close();
    }
    _clients.clear();

    await _messageController.close();
    await _connectionController.close();
    await _disconnectionController.close();
  }

  /// 处理新连接
  void _handleConnection(WebSocketChannel channel, String? ipAddress) {
    print('新的 WebSocket 客户端连接: ${ipAddress ?? '未知IP'}');

    final client = WebSocketClient(
      id: _uuid.v4(),
      channel: channel,
      connectedAt: DateTime.now(),
      ipAddress: ipAddress,
    );

    _clients.add(client);
    _connectionController.add(client);

    // 监听消息
    channel.stream.listen(
      (message) => _handleMessage(client, message),
      onDone: () => _handleDisconnect(client),
      onError: (error) {
        print('WebSocket 错误: $error');
        _handleDisconnect(client);
      },
    );
  }

  /// 处理消息
  void _handleMessage(WebSocketClient client, dynamic message) {
    try {
      final data = jsonDecode(message as String);
      final wsMessage = WebSocketMessage.fromJson(data);

      // 更新客户端信息
      if (wsMessage.type == WebSocketMessageTypes.deviceConnected) {
        client.userAgent = wsMessage.data['userAgent'] as String?;
        client.customName = wsMessage.data['deviceName'] as String?;
        print('设备已连接: ${client.deviceName} (${client.ipAddress})');
      }

      // 心跳消息
      if (wsMessage.type == WebSocketMessageTypes.keepAlive) {
        client.isAlive = true;
        return;
      }

      _messageController.add(wsMessage);
    } catch (e) {
      print('消息解析错误: $e');
    }
  }

  /// 处理断开连接
  void _handleDisconnect(WebSocketClient client) {
    print('WebSocket 客户端断开连接');
    _clients.remove(client);
    _disconnectionController.add(client);
  }

  /// 发送消息给所有客户端
  void broadcast(WebSocketMessage message) {
    final json = jsonEncode(message.toJson());

    for (final client in _clients) {
      try {
        client.channel.sink.add(json);
      } catch (e) {
        print('发送消息失败: $e');
      }
    }
  }

  /// 发送消息给特定客户端
  void sendToClient(WebSocketClient client, WebSocketMessage message) {
    try {
      final json = jsonEncode(message.toJson());
      client.channel.sink.add(json);
    } catch (e) {
      print('发送消息失败: $e');
    }
  }

  /// 发送消息给指定 ID 的客户端
  void sendToClientById(String clientId, WebSocketMessage message) {
    final client = _clients.firstWhere(
      (c) => c.id == clientId,
      orElse: () => throw Exception('客户端不存在: $clientId'),
    );
    sendToClient(client, message);
  }

  /// 发送传输准备消息给指定客户端
  void sendTransferReadyToClient({
    required String clientId,
    required String batchId,
    required int count,
    required int totalSize,
    required List<String> fileNames,
    required List<String> fileIds,
  }) {
    final client = _clients.firstWhere(
      (c) => c.id == clientId,
      orElse: () => throw Exception('客户端不存在: $clientId'),
    );
    sendToClient(client, WebSocketMessage.transferReady(
      batchId: batchId,
      count: count,
      totalSize: totalSize,
      fileNames: fileNames,
      fileIds: fileIds,
    ));
  }

  /// 启动心跳检测
  void _startKeepAlive() {
    _keepAliveTimer = Timer.periodic(
      AppConstants.keepAliveInterval,
      (timer) => _checkClients(),
    );
  }

  /// 检查客户端状态
  void _checkClients() {
    final now = DateTime.now();
    final clientsToRemove = <WebSocketClient>[];

    for (final client in _clients) {
      // 检查是否超时（超过 60 秒没有响应）
      if (now.difference(client.connectedAt).inSeconds > 60 && !client.isAlive) {
        clientsToRemove.add(client);
        continue;
      }

      // 发送心跳
      client.isAlive = false;
      sendToClient(client, WebSocketMessage.keepAlive());
    }

    // 移除超时客户端
    for (final client in clientsToRemove) {
      _clients.remove(client);
      client.channel.sink.close();
      _disconnectionController.add(client);
    }
  }

  /// 发送语言变更消息
  void sendLanguageChanged({
    required String language,
  }) {
    broadcast(WebSocketMessage.languageChanged(
      language: language,
    ));
  }

  /// 发送传输准备消息
  void sendTransferReady({
    required String batchId,
    required int count,
    required int totalSize,
    required List<String> fileNames,
    required List<String> fileIds,
  }) {
    broadcast(WebSocketMessage.transferReady(
      batchId: batchId,
      count: count,
      totalSize: totalSize,
      fileNames: fileNames,
      fileIds: fileIds,
    ));
  }

  /// 发送进度消息
  void sendProgress({
    required String batchId,
    required String currentFile,
    required int currentIndex,
    required int total,
    required double percent,
    required String speed,
  }) {
    broadcast(WebSocketMessage.progress(
      batchId: batchId,
      currentFile: currentFile,
      currentIndex: currentIndex,
      total: total,
      percent: percent,
      speed: speed,
    ));
  }

  /// 发送传输完成消息
  void sendTransferComplete({
    required String batchId,
    required String status,
    String? message,
  }) {
    broadcast(WebSocketMessage.transferComplete(
      batchId: batchId,
      status: status,
      message: message,
    ));
  }

  /// 发送错误消息
  void sendError({
    required String code,
    required String message,
  }) {
    broadcast(WebSocketMessage.error(
      code: code,
      message: message,
    ));
  }
}
