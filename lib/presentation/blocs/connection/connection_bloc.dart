import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/ip_utils.dart';
import '../../../data/services/http_server_service.dart';
import '../../../data/services/websocket_service.dart';

part 'connection_event.dart';
part 'connection_state.dart';

/// 连接 BLoC
class ConnectionBloc extends Bloc<ConnectionEvent, ConnState> {
  final HttpServerService _httpServer;
  final WebSocketService _webSocket;

  StreamSubscription? _connectionSubscription;
  StreamSubscription? _disconnectionSubscription;

  ConnectionBloc({
    required HttpServerService httpServer,
    required WebSocketService webSocket,
  })  : _httpServer = httpServer,
        _webSocket = webSocket,
        super(const ConnState()) {
    on<ConnectionInitialize>(_onInitialize);
    on<ConnectionStartServer>(_onStartServer);
    on<ConnectionStopServer>(_onStopServer);
    on<ConnectionClientConnected>(_onClientConnected);
    on<ConnectionClientDisconnected>(_onClientDisconnected);
    on<ConnectionNetworkChanged>(_onNetworkChanged);
    on<ConnectionSelectDevice>(_onSelectDevice);
    on<ConnectionDeselectDevice>(_onDeselectDevice);
  }

  /// 初始化
  Future<void> _onInitialize(
    ConnectionInitialize event,
    Emitter<ConnState> emit,
  ) async {
    emit(state.copyWith(status: ConnectionStatus.initializing));

    // 检查网络状态
    final isWifi = await IpUtils.isWifiConnected();
    if (!isWifi) {
      emit(state.copyWith(
        status: ConnectionStatus.error,
        errorMessage: '请连接到 WiFi 网络',
      ));
      return;
    }

    // 获取 IP 地址
    final ip = await IpUtils.getBestIP();
    if (ip == null) {
      emit(state.copyWith(
        status: ConnectionStatus.error,
        errorMessage: '无法获取 IP 地址',
      ));
      return;
    }

    emit(state.copyWith(
      status: ConnectionStatus.ready,
      ipAddress: ip,
      port: AppConstants.defaultPort,
    ));

    // 监听网络变化
    IpUtils.onConnectivityChanged.listen((_) {
      add(const ConnectionNetworkChanged());
    });
  }

  /// 启动服务器
  Future<void> _onStartServer(
    ConnectionStartServer event,
    Emitter<ConnState> emit,
  ) async {
    if (state.isRunning) return;

    emit(state.copyWith(status: ConnectionStatus.starting));

    try {
      // 启动 WebSocket 服务
      _webSocket.initialize();

      // 将 WebSocket 处理器注册到 HTTP 服务器
      _httpServer.setWebSocketHandler(_webSocket.handler);

      // 启动 HTTP 服务器
      await _httpServer.start(port: event.port ?? AppConstants.defaultPort);

      // 订阅连接事件
      _connectionSubscription = _webSocket.connectionStream.listen((client) {
        add(ConnectionClientConnected(
          clientId: client.id,
          userAgent: client.userAgent,
          deviceName: client.deviceName,
          ipAddress: client.ipAddress,
        ));
      });

      _disconnectionSubscription = _webSocket.disconnectionStream.listen((client) {
        add(ConnectionClientDisconnected(clientId: client.id));
      });

      emit(state.copyWith(
        status: ConnectionStatus.waiting,
        isRunning: true,
        ipAddress: _httpServer.ipAddress,
        port: _httpServer.port,
        connectedClients: 0,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ConnectionStatus.error,
        errorMessage: '启动服务器失败: $e',
      ));
    }
  }

  /// 停止服务器
  Future<void> _onStopServer(
    ConnectionStopServer event,
    Emitter<ConnState> emit,
  ) async {
    if (!state.isRunning) return;

    await _connectionSubscription?.cancel();
    await _disconnectionSubscription?.cancel();
    await _httpServer.stop();
    await _webSocket.dispose();

    emit(const ConnState(
      status: ConnectionStatus.ready,
    ));
  }

  /// 客户端连接
  void _onClientConnected(
    ConnectionClientConnected event,
    Emitter<ConnState> emit,
  ) {
    final newDevice = ConnectedDevice(
      id: event.clientId,
      name: event.deviceName,
      userAgent: event.userAgent,
      ipAddress: event.ipAddress,
      connectedAt: DateTime.now(),
    );

    final updatedDevices = [...state.devices, newDevice];

    // 如果是第一个设备，自动选中
    final selectedId = state.selectedDeviceId ?? event.clientId;

    emit(state.copyWith(
      status: ConnectionStatus.connected,
      connectedClients: state.connectedClients + 1,
      lastConnectedUserAgent: event.userAgent,
      devices: updatedDevices,
      selectedDeviceId: selectedId,
    ));
  }

  /// 客户端断开
  void _onClientDisconnected(
    ConnectionClientDisconnected event,
    Emitter<ConnState> emit,
  ) {
    final newCount = state.connectedClients - 1;
    final updatedDevices = state.devices.where((d) => d.id != event.clientId).toList();

    // 如果断开的设备是选中的设备，清空选择
    String? newSelectedId = state.selectedDeviceId;
    if (state.selectedDeviceId == event.clientId) {
      newSelectedId = updatedDevices.isNotEmpty ? updatedDevices.first.id : null;
    }

    emit(state.copyWith(
      status: newCount > 0 ? ConnectionStatus.connected : ConnectionStatus.waiting,
      connectedClients: newCount < 0 ? 0 : newCount,
      devices: updatedDevices,
      selectedDeviceId: newSelectedId,
    ));
  }

  /// 选择设备
  void _onSelectDevice(
    ConnectionSelectDevice event,
    Emitter<ConnState> emit,
  ) {
    emit(state.copyWith(selectedDeviceId: event.deviceId));
  }

  /// 取消选择设备
  void _onDeselectDevice(
    ConnectionDeselectDevice event,
    Emitter<ConnState> emit,
  ) {
    emit(state.copyWith(selectedDeviceId: null));
  }

  /// 网络变化
  Future<void> _onNetworkChanged(
    ConnectionNetworkChanged event,
    Emitter<ConnState> emit,
  ) async {
    final newIp = await IpUtils.getBestIP();

    if (newIp != state.ipAddress) {
      // IP 发生变化，需要重启服务器
      if (state.isRunning) {
        add(const ConnectionStopServer());
      }

      emit(state.copyWith(
        ipAddress: newIp,
        status: newIp == null ? ConnectionStatus.error : ConnectionStatus.ready,
        errorMessage: newIp == null ? '网络连接已断开' : null,
      ));
    }
  }

  @override
  Future<void> close() {
    _connectionSubscription?.cancel();
    _disconnectionSubscription?.cancel();
    _httpServer.stop();
    _webSocket.dispose();
    return super.close();
  }
}
