part of 'connection_bloc.dart';

/// 连接状态
enum ConnectionStatus {
  initial,
  initializing,
  ready,
  starting,
  waiting,
  connected,
  error,
}

/// 连接设备信息
class ConnectedDevice extends Equatable {
  final String id;
  final String name;
  final String? userAgent;
  final String? ipAddress;
  final DateTime connectedAt;

  const ConnectedDevice({
    required this.id,
    required this.name,
    this.userAgent,
    this.ipAddress,
    required this.connectedAt,
  });

  @override
  List<Object?> get props => [id, name, userAgent, ipAddress, connectedAt];
}

/// 连接状态类
class ConnState extends Equatable {
  final ConnectionStatus status;
  final bool isRunning;
  final String? ipAddress;
  final int port;
  final int connectedClients;
  final String? lastConnectedUserAgent;
  final String? errorMessage;
  final List<ConnectedDevice> devices;
  final String? selectedDeviceId;

  const ConnState({
    this.status = ConnectionStatus.initial,
    this.isRunning = false,
    this.ipAddress,
    this.port = AppConstants.defaultPort,
    this.connectedClients = 0,
    this.lastConnectedUserAgent,
    this.errorMessage,
    this.devices = const [],
    this.selectedDeviceId,
  });

  /// 服务器 URL
  String? get serverUrl {
    if (ipAddress == null) return null;
    return 'http://$ipAddress:$port';
  }

  /// 是否已连接客户端
  bool get hasConnectedClients => connectedClients > 0;

  /// 是否有选中的设备
  bool get hasSelectedDevice => selectedDeviceId != null;

  /// 获取选中的设备
  ConnectedDevice? get selectedDevice {
    if (selectedDeviceId == null) return null;
    try {
      return devices.firstWhere((d) => d.id == selectedDeviceId);
    } catch (_) {
      return null;
    }
  }

  ConnState copyWith({
    ConnectionStatus? status,
    bool? isRunning,
    String? ipAddress,
    int? port,
    int? connectedClients,
    String? lastConnectedUserAgent,
    String? errorMessage,
    List<ConnectedDevice>? devices,
    String? selectedDeviceId,
  }) {
    return ConnState(
      status: status ?? this.status,
      isRunning: isRunning ?? this.isRunning,
      ipAddress: ipAddress ?? this.ipAddress,
      port: port ?? this.port,
      connectedClients: connectedClients ?? this.connectedClients,
      lastConnectedUserAgent: lastConnectedUserAgent ?? this.lastConnectedUserAgent,
      errorMessage: errorMessage ?? this.errorMessage,
      devices: devices ?? this.devices,
      selectedDeviceId: selectedDeviceId ?? this.selectedDeviceId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        isRunning,
        ipAddress,
        port,
        connectedClients,
        lastConnectedUserAgent,
        errorMessage,
        devices,
        selectedDeviceId,
      ];

  @override
  String toString() =>
      'ConnState(status: $status, isRunning: $isRunning, clients: $connectedClients)';
}
