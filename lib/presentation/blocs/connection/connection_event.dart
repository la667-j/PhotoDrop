part of 'connection_bloc.dart';

/// 连接事件
abstract class ConnectionEvent extends Equatable {
  const ConnectionEvent();

  @override
  List<Object?> get props => [];
}

/// 初始化
class ConnectionInitialize extends ConnectionEvent {
  const ConnectionInitialize();
}

/// 启动服务器
class ConnectionStartServer extends ConnectionEvent {
  final int? port;

  const ConnectionStartServer({this.port});

  @override
  List<Object?> get props => [port];
}

/// 停止服务器
class ConnectionStopServer extends ConnectionEvent {
  const ConnectionStopServer();
}

/// 客户端连接
class ConnectionClientConnected extends ConnectionEvent {
  final String clientId;
  final String? userAgent;
  final String deviceName;
  final String? ipAddress;

  const ConnectionClientConnected({
    required this.clientId,
    this.userAgent,
    required this.deviceName,
    this.ipAddress,
  });

  @override
  List<Object?> get props => [clientId, userAgent, deviceName, ipAddress];
}

/// 客户端断开
class ConnectionClientDisconnected extends ConnectionEvent {
  final String clientId;

  const ConnectionClientDisconnected({required this.clientId});

  @override
  List<Object?> get props => [clientId];
}

/// 网络变化
class ConnectionNetworkChanged extends ConnectionEvent {
  const ConnectionNetworkChanged();
}

/// 选择设备
class ConnectionSelectDevice extends ConnectionEvent {
  final String deviceId;

  const ConnectionSelectDevice(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

/// 取消选择设备
class ConnectionDeselectDevice extends ConnectionEvent {
  const ConnectionDeselectDevice();
}
