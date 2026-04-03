import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/websocket_message.dart';
import '../../../data/services/websocket_service.dart';

/// 语言 Cubit
class LocaleCubit extends Cubit<Locale> {
  static const String _localeKey = 'app_locale';
  WebSocketService? _webSocketService;
  StreamSubscription? _connectionSubscription;

  LocaleCubit() : super(const Locale('zh')) {
    _loadSavedLocale();
  }

  /// 设置 WebSocket 服务（用于发送语言变更消息）
  void setWebSocketService(WebSocketService service) {
    _webSocketService = service;

    // 监听新连接，向新连接的客户端发送当前语言设置
    _connectionSubscription?.cancel();
    _connectionSubscription = service.connectionStream.listen((client) {
      // 向新连接的客户端发送当前语言
      service.sendToClient(
        client,
        WebSocketMessage.languageChanged(language: state.languageCode),
      );
    });
  }

  @override
  Future<void> close() {
    _connectionSubscription?.cancel();
    return super.close();
  }

  /// 加载保存的语言设置
  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localeCode = prefs.getString(_localeKey);
      if (localeCode != null) {
        emit(Locale(localeCode));
      }
    } catch (e) {
      // 使用默认语言
    }
  }

  /// 切换语言
  Future<void> setLocale(Locale locale) async {
    emit(locale);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, locale.languageCode);

      // 发送语言变更消息给所有连接的电脑
      _webSocketService?.sendLanguageChanged(
        language: locale.languageCode,
      );
    } catch (e) {
      // 保存失败
    }
  }

  /// 切换到中文
  Future<void> setChinese() => setLocale(const Locale('zh'));

  /// 切换到英文
  Future<void> setEnglish() => setLocale(const Locale('en'));

  /// 当前是否是中文
  bool get isChinese => state.languageCode == 'zh';

  /// 当前是否是英文
  bool get isEnglish => state.languageCode == 'en';
}
