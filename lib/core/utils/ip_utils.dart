import 'dart:io';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// IP 地址工具类
class IpUtils {
  IpUtils._();

  static final NetworkInfo _networkInfo = NetworkInfo();
  static final Connectivity _connectivity = Connectivity();

  /// 获取 WiFi IP 地址
  static Future<String?> getWifiIP() async {
    try {
      // 检查网络连接状态
      final connectivityResult = await _connectivity.checkConnectivity();

      // 只在 WiFi 连接时获取 IP
      if (connectivityResult.contains(ConnectivityResult.wifi)) {
        String? ip = await _networkInfo.getWifiIP();

        // 过滤无效 IP
        if (ip != null &&
            ip.isNotEmpty &&
            ip != '127.0.0.1' &&
            !ip.startsWith('0.') &&
            !ip.startsWith('255.')) {
          return ip;
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// 获取所有网络接口的 IP 地址
  static Future<List<String>> getAllIPs() async {
    final List<String> ips = [];

    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );

      for (final interface in interfaces) {
        for (final address in interface.addresses) {
          if (!address.isLoopback &&
              !address.address.startsWith('0.') &&
              !address.address.startsWith('255.')) {
            ips.add(address.address);
          }
        }
      }
    } catch (e) {
      // 忽略错误
    }

    return ips;
  }

  /// 获取最佳 IP 地址（优先 WiFi）
  static Future<String?> getBestIP() async {
    // 首先尝试 WiFi IP
    final wifiIP = await getWifiIP();
    if (wifiIP != null) {
      return wifiIP;
    }

    // 回退到第一个可用 IP
    final allIPs = await getAllIPs();
    if (allIPs.isNotEmpty) {
      return allIPs.first;
    }

    return null;
  }

  /// 检查是否连接到 WiFi
  static Future<bool> isWifiConnected() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult.contains(ConnectivityResult.wifi);
  }

  /// 监听网络变化
  static Stream<List<ConnectivityResult>> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged;
  }

  /// 生成服务器 URL
  static String generateServerUrl(String ip, int port) {
    return 'http://$ip:$port';
  }

  /// 生成 WebSocket URL
  static String generateWebSocketUrl(String ip, int port) {
    return 'ws://$ip:$port/ws';
  }
}
