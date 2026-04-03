import 'dart:io';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;

/// 文件工具类
class FileUtils {
  FileUtils._();

  /// 格式化文件大小
  static String formatFileSize(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 B';

    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (bytes.bitLength ~/ 10).clamp(0, suffixes.length - 1);

    if (i == 0) return '$bytes ${suffixes[i]}';

    final value = bytes / (1024 << (i - 1) * 10);
    return '${value.toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  /// 格式化传输速度
  static String formatSpeed(double bytesPerSecond, {int decimals = 1}) {
    return '${formatFileSize(bytesPerSecond.toInt(), decimals: decimals)}/s';
  }

  /// 格式化时长
  static String formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}秒';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}分${duration.inSeconds % 60}秒';
    } else {
      return '${duration.inHours}时${duration.inMinutes % 60}分';
    }
  }

  /// 估算剩余时间
  static String estimateRemainingTime(
    int totalBytes,
    int transferredBytes,
    double speed,
  ) {
    if (speed <= 0) return '计算中...';

    final remainingBytes = totalBytes - transferredBytes;
    final remainingSeconds = remainingBytes / speed;

    if (remainingSeconds < 1) return '即将完成';

    return formatDuration(Duration(seconds: remainingSeconds.ceil()));
  }

  /// 获取 MIME 类型
  static String getMimeType(String filePath) {
    final mimeType = lookupMimeType(filePath);
    return mimeType ?? 'application/octet-stream';
  }

  /// 从 MIME 类型获取文件扩展名
  static String? getExtensionFromMimeType(String mimeType) {
    final extensions = extensionFromMime(mimeType);
    return extensions;
  }

  /// 安全的文件名（移除非法字符）
  static String sanitizeFileName(String fileName) {
    // 移除非法字符
    final sanitized = fileName
        .replaceAll(RegExp(r'[<>"/\\|?*]'), '_')
        .replaceAll(RegExp(r'[\x00-\x1f]'), '');

    // 限制长度
    if (sanitized.length > 200) {
      final ext = path.extension(sanitized);
      return '${sanitized.substring(0, 200 - ext.length)}$ext';
    }

    return sanitized;
  }

  /// 生成唯一文件名
  static String generateUniqueFileName(
    String originalName, {
    String? prefix,
  }) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = path.extension(originalName);
    final name = path.basenameWithoutExtension(originalName);
    final prefixStr = prefix != null ? '${prefix}_' : '';

    return '$prefixStr${name}_$timestamp$ext';
  }

  /// 检查是否为图片文件
  static bool isImage(String filePath) {
    final mimeType = getMimeType(filePath);
    return mimeType.startsWith('image/');
  }

  /// 检查文件是否存在
  static Future<bool> exists(String filePath) async {
    final file = File(filePath);
    return await file.exists();
  }

  /// 获取文件大小
  static Future<int> getFileSize(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      return await file.length();
    }
    return 0;
  }

  /// 计算进度百分比
  static double calculateProgress(int current, int total) {
    if (total <= 0) return 0.0;
    return (current / total * 100).clamp(0, 100);
  }

  /// 格式化进度百分比
  static String formatProgress(double progress, {int decimals = 0}) {
    return '${progress.toStringAsFixed(decimals)}%';
  }
}
