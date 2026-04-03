/// 应用常量配置
class AppConstants {
  AppConstants._();

  // 服务器配置
  static const int defaultPort = 8080;
  static const String webSocketPath = '/ws';
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration keepAliveInterval = Duration(seconds: 10);

  // 文件传输配置
  static const int maxConcurrentDownloads = 3;
  static const int defaultThumbnailSize = 200;
  static const int largeFileThreshold = 10 * 1024 * 1024; // 10MB
  static const int downloadChunkSize = 64 * 1024; // 64KB

  // 分页配置
  static const int photosPageSize = 50;

  // 动画时长
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // 缓存配置
  static const int maxThumbnailCacheSize = 100;
  static const Duration cacheExpiration = Duration(hours: 1);

  // 下载延迟（避免浏览器阻止）
  static const int autoDownloadDelayMs = 500;
}

/// WebSocket 消息类型
class WebSocketMessageTypes {
  WebSocketMessageTypes._();

  static const String deviceConnected = 'device_connected';
  static const String deviceDisconnected = 'device_disconnected';
  static const String languageChanged = 'language_changed';
  static const String transferReady = 'transfer_ready';
  static const String transferAccept = 'transfer_accept';
  static const String transferReject = 'transfer_reject';
  static const String progress = 'progress';
  static const String transferComplete = 'transfer_complete';
  static const String error = 'error';
  static const String keepAlive = 'keep_alive';
}

/// 错误代码
class ErrorCodes {
  ErrorCodes._();

  static const String disconnected = 'DISCONNECTED';
  static const String timeout = 'TIMEOUT';
  static const String rejected = 'REJECTED';
  static const String networkError = 'NETWORK_ERROR';
  static const String fileNotFound = 'FILE_NOT_FOUND';
  static const String permissionDenied = 'PERMISSION_DENIED';
  static const String serverError = 'SERVER_ERROR';
}

/// 路由名称
class RouteNames {
  RouteNames._();

  static const String home = '/';
  static const String photoSelection = '/select';
  static const String transferProgress = '/transfer';
}
