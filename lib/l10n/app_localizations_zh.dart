// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'PhotoDrop';

  @override
  String get appSubtitle => '手机向电脑快速传输照片';

  @override
  String get startServer => '启动服务器';

  @override
  String get stopServer => '停止服务器';

  @override
  String get selectPhotos => '选择照片';

  @override
  String get sendToDevice => '发送到此设备';

  @override
  String get waitingForDevice => '等待设备连接...';

  @override
  String get pleaseSelectDevice => '请选择接收设备';

  @override
  String get connectedDevices => '已连接设备';

  @override
  String get openInBrowser => '在电脑浏览器中打开';

  @override
  String get copyAddress => '地址已复制';

  @override
  String get waitingForConnection => '等待电脑连接...';

  @override
  String get enterAddressInBrowser => '在电脑浏览器输入上方地址';

  @override
  String get tapToStartServer => '点击下方按钮启动服务器';

  @override
  String get sameWifiRequired => '确保手机和电脑连接到同一 WiFi';

  @override
  String get selectPhotosTitle => '选择照片';

  @override
  String get clear => '清空';

  @override
  String get send => '发送';

  @override
  String selectedCount(Object count) {
    return '已选择 $count 张';
  }

  @override
  String get transferring => '传输中...';

  @override
  String get transferComplete => '传输完成！';

  @override
  String get transferFailed => '传输失败';

  @override
  String get waitingForAccept => '等待电脑接收...';

  @override
  String get preparing => '准备中...';

  @override
  String get cancel => '取消';

  @override
  String get retry => '重试';

  @override
  String get done => '完成';

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get chinese => '中文';

  @override
  String get english => '英文';

  @override
  String get deviceSettings => '设备设置';

  @override
  String get deviceName => '设备名称';

  @override
  String get save => '保存';

  @override
  String get close => '关闭';

  @override
  String get unknownDevice => '未知设备';

  @override
  String get noDeviceConnected => '暂无设备连接';

  @override
  String get device => '设备';

  @override
  String get ready => '准备就绪';

  @override
  String get startingServer => '正在启动...';

  @override
  String get initializing => '正在初始化...';

  @override
  String get checkingNetwork => '正在检查网络状态';

  @override
  String get tapToStart => '点击启动服务器';

  @override
  String get startingService => '正在启动服务...';

  @override
  String get waitingForBrowser => '等待电脑端连接...';

  @override
  String get pcConnected => '电脑已连接';

  @override
  String get sendAnotherBatch => '再发一批';

  @override
  String get back => '返回';

  @override
  String secondsAgo(Object count) {
    return '$count秒前';
  }

  @override
  String minutesAgo(Object count) {
    return '$count分钟前';
  }

  @override
  String hoursAgo(Object count) {
    return '$count小时前';
  }

  @override
  String get ipAddress => 'IP';

  @override
  String get unknownIP => '未知IP';
}
