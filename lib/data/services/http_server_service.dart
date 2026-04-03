import 'dart:async';
import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/file_utils.dart';
import '../../core/utils/ip_utils.dart';
import '../models/photo_model.dart';

/// HTTP 文件请求处理器
typedef FileRequestHandler = Future<File?> Function(String photoId);

/// HTTP 服务器服务
class HttpServerService {
  HttpServer? _server;
  Router? _router;
  String? _ipAddress;
  int _port = AppConstants.defaultPort;

  // 文件下载处理器
  FileRequestHandler? _fileHandler;

  // WebSocket 处理器
  Handler? _wsHandler;

  // 批次信息
  final Map<String, List<PhotoModel>> _batches = {};

  /// 服务器是否运行中
  bool get isRunning => _server != null;

  /// 服务器 URL
  String? get serverUrl {
    if (_ipAddress == null) return null;
    return 'http://$_ipAddress:$_port';
  }

  /// 当前 IP 地址
  String? get ipAddress => _ipAddress;

  /// 当前端口
  int get port => _port;

  /// 启动服务器
  Future<void> start({int port = AppConstants.defaultPort}) async {
    if (_server != null) {
      throw Exception('服务器已在运行');
    }

    _port = port;

    // 获取 IP 地址
    _ipAddress = await IpUtils.getBestIP();
    if (_ipAddress == null) {
      throw Exception('无法获取 IP 地址，请检查网络连接');
    }

    // 创建路由
    _router = Router();
    _setupRoutes();

    // 创建处理器链
    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(_corsMiddleware())
        .addHandler(_router!.call);

    // 绑定服务器
    _server = await HttpServer.bind(
      InternetAddress.anyIPv4,
      _port,
      shared: true,
    );

    // 开始监听请求
    shelf_io.serveRequests(_server!, handler);

    print('HTTP 服务器已启动: $serverUrl');
  }

  /// 停止服务器
  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    _router = null;
    _batches.clear();
    print('HTTP 服务器已停止');
  }

  /// 设置文件处理器
  void setFileHandler(FileRequestHandler handler) {
    _fileHandler = handler;
  }

  /// 设置 WebSocket 处理器
  void setWebSocketHandler(dynamic handler) {
    _wsHandler = handler as Handler?;
  }

  /// 注册批次
  void registerBatch(String batchId, List<PhotoModel> photos) {
    _batches[batchId] = photos;
  }

  /// 注销批次
  void unregisterBatch(String batchId) {
    _batches.remove(batchId);
  }

  /// 设置路由
  void _setupRoutes() {
    // 根路径 - 返回接收页面
    _router!.get('/', _handleIndex);

    // 健康检查
    _router!.get('/health', _handleHealth);

    // WebSocket 路径
    _router!.get('/ws', _handleWebSocket);

    // 下载文件
    _router!.get('/download/<batchId>/<fileId>', _handleDownload);

    // 获取批次信息
    _router!.get('/batch/<batchId>', _handleBatchInfo);

    // 静态资源
    _router!.get('/static/<path|[^/]+>', _handleStatic);
  }

  /// 处理 WebSocket 升级
  Future<Response> _handleWebSocket(Request request) async {
    if (_wsHandler != null) {
      return _wsHandler!(request);
    }
    return Response.notFound('WebSocket 未启用');
  }

  /// CORS 中间件
  Middleware _corsMiddleware() {
    return createMiddleware(
      requestHandler: (Request request) async {
        if (request.method == 'OPTIONS') {
          return Response.ok('', headers: _corsHeaders);
        }
        return null;
      },
      responseHandler: (Response response) {
        return response.change(headers: _corsHeaders);
      },
    );
  }

  /// CORS 响应头
  Map<String, String> get _corsHeaders => {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept',
  };

  /// 处理首页请求
  Future<Response> _handleIndex(Request request) async {
    final html = await _getWebPageHtml();
    return Response.ok(
      html,
      headers: {'Content-Type': 'text/html; charset=utf-8'},
    );
  }

  /// 处理健康检查
  Future<Response> _handleHealth(Request request) async {
    return Response.ok(
      '{"status": "ok", "timestamp": "${DateTime.now().toIso8601String()}"}',
      headers: {'Content-Type': 'application/json'},
    );
  }

  /// 处理文件下载
  Future<Response> _handleDownload(
    Request request,
    String batchId,
    String fileId,
  ) async {
    try {
      // 查找照片
      final photos = _batches[batchId];
      if (photos == null) {
        return Response.notFound('批次不存在');
      }

      final photo = photos.firstWhere(
        (p) => p.id == fileId,
        orElse: () => throw Exception('文件不存在'),
      );

      // 获取文件路径
      final filePath = photo.path;
      if (filePath == null || !await File(filePath).exists()) {
        // 尝试使用处理器获取文件
        if (_fileHandler != null) {
          final file = await _fileHandler!(fileId);
          if (file != null && await file.exists()) {
            return _serveFile(file, photo.fileName, photo.mimeType);
          }
        }
        return Response.notFound('文件不存在');
      }

      final file = File(filePath);
      return _serveFile(file, photo.fileName, photo.mimeType);
    } catch (e) {
      return Response.internalServerError(body: '下载失败: $e');
    }
  }

  /// 提供文件下载
  Future<Response> _serveFile(File file, String fileName, String mimeType) async {
    final fileStat = await file.stat();
    final fileSize = fileStat.size;

    // 创建文件流
    final stream = file.openRead();

    return Response.ok(
      stream,
      headers: {
        'Content-Type': mimeType,
        'Content-Length': fileSize.toString(),
        'Content-Disposition': 'attachment; filename="${FileUtils.sanitizeFileName(fileName)}"',
        'Accept-Ranges': 'bytes',
      },
    );
  }

  /// 处理批次信息请求
  Future<Response> _handleBatchInfo(
    Request request,
    String batchId,
  ) async {
    final photos = _batches[batchId];
    if (photos == null) {
      return Response.notFound('批次不存在');
    }

    final info = {
      'batchId': batchId,
      'count': photos.length,
      'totalSize': photos.fold<int>(0, (sum, p) => sum + p.size),
      'files': photos.map((p) => {
        'id': p.id,
        'name': p.fileName,
        'size': p.size,
        'mimeType': p.mimeType,
      }).toList(),
    };

    return Response.ok(
      jsonEncode(info),
      headers: {'Content-Type': 'application/json'},
    );
  }

  /// 处理静态资源
  Future<Response> _handleStatic(Request request, String filePath) async {
    // 静态资源将通过嵌入的字符串提供
    if (filePath == 'style.css') {
      return Response.ok(
        _getCssContent(),
        headers: {'Content-Type': 'text/css'},
      );
    } else if (filePath == 'app.js') {
      return Response.ok(
        _getJsContent(),
        headers: {'Content-Type': 'application/javascript'},
      );
    }

    return Response.notFound('资源不存在');
  }

  /// 获取网页 HTML
  Future<String> _getWebPageHtml() async {
    return '''<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PhotoDrop - 接收照片</title>
    <link rel="stylesheet" href="/static/style.css">
</head>
<body>
    <div class="container">
        <header>
            <div class="header-top">
                <h1>📸 PhotoDrop</h1>
                <button id="settings-btn" class="settings-btn" title="设置">⚙️</button>
            </div>
            <p class="subtitle">手机向电脑快速传输照片</p>
            <p id="device-name-display" class="device-name-display"></p>
        </header>

        <main>
            <div id="status-card" class="status-card waiting">
                <div class="status-icon">⏳</div>
                <h2 id="status-title">等待连接...</h2>
                <p id="status-desc">请在手机上选择照片并发送</p>
            </div>

            <div id="progress-section" class="progress-section hidden">
                <div class="progress-header">
                    <span id="current-file">准备中...</span>
                    <span id="progress-count">0/0</span>
                </div>
                <div class="progress-bar">
                    <div id="progress-fill" class="progress-fill" style="width: 0%"></div>
                </div>
                <div class="progress-info">
                    <span id="progress-percent">0%</span>
                    <span id="transfer-speed">-</span>
                </div>
            </div>

            <div id="file-list" class="file-list"></div>
        </main>

        <footer>
            <p>保持此页面打开以接收照片</p>
        </footer>
    </div>

    <!-- 设置对话框 -->
    <div id="settings-modal" class="modal hidden">
        <div class="modal-content">
            <h3>设备设置</h3>
            <label for="device-name-input">设备名称：</label>
            <input type="text" id="device-name-input" placeholder="输入设备名称" maxlength="20">
            <div class="modal-buttons">
                <button id="cancel-btn">取消</button>
                <button id="save-btn" class="primary">保存</button>
            </div>
        </div>
    </div>

    <script src="/static/app.js"></script>
</body>
</html>''';
  }

  /// 获取 CSS 内容
  String _getCssContent() {
    return '''* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    min-height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
    padding: 20px;
}

.container {
    background: white;
    border-radius: 20px;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
    max-width: 500px;
    width: 100%;
    padding: 40px;
}

header {
    text-align: center;
    margin-bottom: 30px;
}

.header-top {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;
    margin-bottom: 8px;
}

h1 {
    font-size: 28px;
    color: #333;
    margin: 0;
}

.settings-btn {
    background: none;
    border: none;
    font-size: 20px;
    cursor: pointer;
    padding: 4px 8px;
    border-radius: 8px;
    transition: background 0.2s;
}

.settings-btn:hover {
    background: #f0f0f0;
}

.subtitle {
    color: #666;
    font-size: 14px;
    margin-bottom: 4px;
}

.device-name-display {
    color: #667eea;
    font-size: 12px;
    font-weight: 500;
}

/* 设置对话框 */
.modal {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: rgba(0, 0, 0, 0.5);
    display: flex;
    justify-content: center;
    align-items: center;
    z-index: 1000;
}

.modal.hidden {
    display: none;
}

.modal-content {
    background: white;
    padding: 24px;
    border-radius: 16px;
    width: 90%;
    max-width: 320px;
}

.modal-content h3 {
    margin: 0 0 16px 0;
    color: #333;
}

.modal-content label {
    display: block;
    margin-bottom: 8px;
    color: #666;
    font-size: 14px;
}

.modal-content input {
    width: 100%;
    padding: 12px;
    border: 1px solid #ddd;
    border-radius: 8px;
    font-size: 14px;
    margin-bottom: 16px;
    box-sizing: border-box;
}

.modal-content input:focus {
    outline: none;
    border-color: #667eea;
}

.modal-buttons {
    display: flex;
    gap: 12px;
}

.modal-buttons button {
    flex: 1;
    padding: 12px;
    border: none;
    border-radius: 8px;
    font-size: 14px;
    cursor: pointer;
    transition: background 0.2s;
}

.modal-buttons button:first-child {
    background: #f5f5f5;
    color: #666;
}

.modal-buttons button.primary {
    background: #667eea;
    color: white;
}

.status-card {
    text-align: center;
    padding: 30px;
    border-radius: 16px;
    margin-bottom: 20px;
    transition: all 0.3s ease;
}

.status-card.waiting {
    background: #f5f5f5;
}

.status-card.connected {
    background: #e8f5e9;
}

.status-card.transferring {
    background: #e3f2fd;
}

.status-card.completed {
    background: #e8f5e9;
}

.status-icon {
    font-size: 48px;
    margin-bottom: 15px;
}

.status-card h2 {
    font-size: 20px;
    color: #333;
    margin-bottom: 8px;
}

.status-card p {
    color: #666;
    font-size: 14px;
}

.progress-section {
    margin-bottom: 20px;
}

.progress-section.hidden {
    display: none;
}

.progress-header {
    display: flex;
    justify-content: space-between;
    margin-bottom: 10px;
    font-size: 14px;
    color: #666;
}

.progress-bar {
    height: 8px;
    background: #e0e0e0;
    border-radius: 4px;
    overflow: hidden;
    margin-bottom: 10px;
}

.progress-fill {
    height: 100%;
    background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
    border-radius: 4px;
    transition: width 0.3s ease;
}

.progress-info {
    display: flex;
    justify-content: space-between;
    font-size: 14px;
    color: #666;
}

.file-list {
    max-height: 200px;
    overflow-y: auto;
}

.file-item {
    display: flex;
    align-items: center;
    padding: 10px;
    border-radius: 8px;
    margin-bottom: 8px;
    background: #f5f5f5;
}

.file-item.success {
    background: #e8f5e9;
}

.file-item.pending {
    background: #fff3e0;
}

.file-icon {
    font-size: 24px;
    margin-right: 12px;
}

.file-info {
    flex: 1;
}

.file-name {
    font-size: 14px;
    color: #333;
    margin-bottom: 2px;
}

.file-size {
    font-size: 12px;
    color: #999;
}

.file-status {
    font-size: 12px;
    color: #666;
}

footer {
    text-align: center;
    margin-top: 30px;
    padding-top: 20px;
    border-top: 1px solid #e0e0e0;
}

footer p {
    color: #999;
    font-size: 12px;
}''';
  }

  /// 获取 JS 内容
  String _getJsContent() {
    return '''// PhotoDrop Web Client
(function() {
    const wsProtocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
    const wsUrl = wsProtocol + '//' + window.location.host + '/ws';

    let ws = null;
    let reconnectTimer = null;
    let currentBatch = null;
    let downloadQueue = [];
    let isDownloading = false;
    let currentLanguage = 'zh';

    // 多语言文本
    const translations = {
        zh: {
            appTitle: 'PhotoDrop - 接收照片',
            subtitle: '手机向电脑快速传输照片',
            waitingTitle: '等待连接...',
            waitingDesc: '请在手机上选择照片并发送',
            connectedTitle: '已连接',
            connectedDesc: '等待手机发送照片...',
            transferringTitle: '正在接收...',
            preparingDownload: '准备下载',
            files: '个文件',
            completedTitle: '传输完成!',
            completedDesc: '所有文件已下载',
            footerText: '保持此页面打开以接收照片',
            settingsTitle: '设备设置',
            deviceNameLabel: '设备名称：',
            deviceNamePlaceholder: '输入设备名称',
            cancelBtn: '取消',
            saveBtn: '保存',
            thisDevice: '本机: ',
            preparing: '准备中...',
            progressCount: '0/0',
            percent: '0%',
            speed: '-',
            transferSpeed: '传输速度',
            errorTitle: '出错了',
            pcWindows: 'Windows 电脑',
            pcMac: 'Mac 电脑',
            pcLinux: 'Linux 电脑',
            pcDefault: '电脑'
        },
        en: {
            appTitle: 'PhotoDrop - Receive Photos',
            subtitle: 'Fast photo transfer from phone to computer',
            waitingTitle: 'Waiting for connection...',
            waitingDesc: 'Please select photos on your phone and send',
            connectedTitle: 'Connected',
            connectedDesc: 'Waiting for photos from phone...',
            transferringTitle: 'Receiving...',
            preparingDownload: 'Preparing to download',
            files: ' files',
            completedTitle: 'Transfer Complete!',
            completedDesc: 'All files downloaded',
            footerText: 'Keep this page open to receive photos',
            settingsTitle: 'Device Settings',
            deviceNameLabel: 'Device Name:',
            deviceNamePlaceholder: 'Enter device name',
            cancelBtn: 'Cancel',
            saveBtn: 'Save',
            thisDevice: 'This device: ',
            preparing: 'Preparing...',
            progressCount: '0/0',
            percent: '0%',
            speed: '-',
            transferSpeed: 'Transfer speed',
            errorTitle: 'Error',
            pcWindows: 'Windows PC',
            pcMac: 'Mac PC',
            pcLinux: 'Linux PC',
            pcDefault: 'Computer'
        }
    };

    // 获取当前语言的文本
    function t(key) {
        return translations[currentLanguage][key] || translations['zh'][key] || key;
    }

    // 更新页面语言
    function updateLanguage(lang) {
        if (lang !== 'zh' && lang !== 'en') return;
        currentLanguage = lang;

        // 更新页面标题
        document.title = t('appTitle');

        // 更新副标题
        const subtitle = document.querySelector('.subtitle');
        if (subtitle) subtitle.textContent = t('subtitle');

        // 更新页脚
        const footer = document.querySelector('footer p');
        if (footer) footer.textContent = t('footerText');

        // 更新设置对话框
        const settingsTitle = document.querySelector('.modal-content h3');
        if (settingsTitle) settingsTitle.textContent = t('settingsTitle');

        const deviceNameLabel = document.querySelector('.modal-content label');
        if (deviceNameLabel) deviceNameLabel.textContent = t('deviceNameLabel');

        const deviceNameInput = document.getElementById('device-name-input');
        if (deviceNameInput) deviceNameInput.placeholder = t('deviceNamePlaceholder');

        const cancelBtn = document.getElementById('cancel-btn');
        if (cancelBtn) cancelBtn.textContent = t('cancelBtn');

        const saveBtn = document.getElementById('save-btn');
        if (saveBtn) saveBtn.textContent = t('saveBtn');

        // 更新当前状态显示
        updateStatusText();

        // 更新设备名称显示
        updateDeviceNameDisplay();
    }

    // 根据当前状态更新文本
    function updateStatusText() {
        const statusCard = document.getElementById('status-card');
        const statusTitle = document.getElementById('status-title');
        const statusDesc = document.getElementById('status-desc');

        if (statusCard.classList.contains('waiting')) {
            statusTitle.textContent = t('waitingTitle');
            statusDesc.textContent = t('waitingDesc');
        } else if (statusCard.classList.contains('connected')) {
            statusTitle.textContent = t('connectedTitle');
            statusDesc.textContent = t('connectedDesc');
        } else if (statusCard.classList.contains('completed')) {
            statusTitle.textContent = t('completedTitle');
            statusDesc.textContent = t('completedDesc');
        }
    }

    // DOM 元素
    const statusCard = document.getElementById('status-card');
    const statusTitle = document.getElementById('status-title');
    const statusDesc = document.getElementById('status-desc');
    const progressSection = document.getElementById('progress-section');
    const currentFile = document.getElementById('current-file');
    const progressCount = document.getElementById('progress-count');
    const progressFill = document.getElementById('progress-fill');
    const progressPercent = document.getElementById('progress-percent');
    const transferSpeed = document.getElementById('transfer-speed');
    const fileList = document.getElementById('file-list');
    const deviceNameDisplay = document.getElementById('device-name-display');
    const settingsBtn = document.getElementById('settings-btn');
    const settingsModal = document.getElementById('settings-modal');
    const deviceNameInput = document.getElementById('device-name-input');
    const saveBtn = document.getElementById('save-btn');
    const cancelBtn = document.getElementById('cancel-btn');

    // 获取或生成设备名称
    function getDeviceName() {
        // 尝试从 localStorage 读取用户设置的名称
        let name = localStorage.getItem('photodrop_device_name');
        if (name) return name;

        // 根据 UserAgent 自动生成
        const ua = navigator.userAgent.toLowerCase();
        if (ua.includes('windows')) return t('pcWindows');
        if (ua.includes('macintosh') || ua.includes('mac os')) return t('pcMac');
        if (ua.includes('linux')) return t('pcLinux');
        return t('pcDefault');
    }

    // 更新设备名称显示
    function updateDeviceNameDisplay() {
        const name = getDeviceName();
        if (deviceNameDisplay) {
            deviceNameDisplay.textContent = t('thisDevice') + name;
        }
    }

    // 打开设置对话框
    function openSettings() {
        deviceNameInput.value = localStorage.getItem('photodrop_device_name') || '';
        settingsModal.classList.remove('hidden');
    }

    // 关闭设置对话框
    function closeSettings() {
        settingsModal.classList.add('hidden');
    }

    // 保存设备名称
    function saveDeviceName() {
        const name = deviceNameInput.value.trim();
        if (name) {
            localStorage.setItem('photodrop_device_name', name);
        } else {
            localStorage.removeItem('photodrop_device_name');
        }
        updateDeviceNameDisplay();
        closeSettings();

        // 如果已连接，重新发送设备信息
        if (ws && ws.readyState === WebSocket.OPEN) {
            sendMessage({
                type: 'device_connected',
                data: {
                    userAgent: navigator.userAgent,
                    deviceName: getDeviceName(),
                    timestamp: new Date().toISOString()
                }
            });
        }
    }

    // 设置事件监听
    if (settingsBtn) {
        settingsBtn.addEventListener('click', openSettings);
    }
    if (saveBtn) {
        saveBtn.addEventListener('click', saveDeviceName);
    }
    if (cancelBtn) {
        cancelBtn.addEventListener('click', closeSettings);
    }
    if (settingsModal) {
        settingsModal.addEventListener('click', (e) => {
            if (e.target === settingsModal) closeSettings();
        });
    }
    if (deviceNameInput) {
        deviceNameInput.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') saveDeviceName();
        });
    }

    function connect() {
        console.log('正在连接 WebSocket...');
        ws = new WebSocket(wsUrl);

        ws.onopen = function() {
            console.log('WebSocket 已连接');
            updateStatus('connected', t('connectedTitle'), t('connectedDesc'));
            updateDeviceNameDisplay();

            // 发送设备信息
            sendMessage({
                type: 'device_connected',
                data: {
                    userAgent: navigator.userAgent,
                    deviceName: getDeviceName(),
                    timestamp: new Date().toISOString()
                }
            });
        };

        ws.onmessage = function(event) {
            const message = JSON.parse(event.data);
            handleMessage(message);
        };

        ws.onclose = function() {
            console.log('WebSocket 已断开');
            updateStatus('waiting', t('waitingTitle'), '请刷新页面重新连接');

            // 自动重连
            reconnectTimer = setTimeout(connect, 3000);
        };

        ws.onerror = function(error) {
            console.error('WebSocket 错误:', error);
        };
    }

    function sendMessage(message) {
        if (ws && ws.readyState === WebSocket.OPEN) {
            ws.send(JSON.stringify(message));
        }
    }

    function handleMessage(message) {
        console.log('收到消息:', message);

        switch (message.type) {
            case 'transfer_ready':
                handleTransferReady(message.data);
                break;
            case 'progress':
                handleProgress(message.data);
                break;
            case 'transfer_complete':
                handleComplete(message.data);
                break;
            case 'error':
                handleError(message.data);
                break;
            case 'language_changed':
                handleLanguageChanged(message.data);
                break;
        }
    }

    function handleLanguageChanged(data) {
        console.log('语言切换:', data.language);
        updateLanguage(data.language);
    }

    async function handleTransferReady(data) {
        currentBatch = data;
        downloadQueue = data.fileNames.map((name, index) => ({
            name: name,
            index: index,
            url: `/download/\${data.batchId}/\${data.fileIds ? data.fileIds[index] : index}`
        }));

        updateStatus('transferring', t('transferringTitle'), t('preparingDownload') + ' ' + data.count + t('files'));
        progressSection.classList.remove('hidden');
        progressCount.textContent = `0/\${data.count}`;

        // 发送接受确认
        sendMessage({
            type: 'transfer_accept',
            data: { batchId: data.batchId }
        });

        // 开始下载
        startDownloadQueue();
    }

    async function startDownloadQueue() {
        if (isDownloading || downloadQueue.length === 0) return;

        isDownloading = true;

        for (let i = 0; i < downloadQueue.length; i++) {
            const file = downloadQueue[i];
            currentFile.textContent = file.name;

            try {
                await downloadFile(file.url, file.name);
                addFileToList(file.name, 'success');
            } catch (error) {
                console.error('下载失败:', error);
                addFileToList(file.name, 'failed');
            }

            progressCount.textContent = `\${i + 1}/\${downloadQueue.length}`;
        }

        isDownloading = false;
    }

    async function downloadFile(url, filename) {
        return new Promise((resolve, reject) => {
            const link = document.createElement('a');
            link.href = url;
            link.download = filename;
            link.style.display = 'none';
            document.body.appendChild(link);

            link.click();

            setTimeout(() => {
                document.body.removeChild(link);
                resolve();
            }, 500);
        });
    }

    function handleProgress(data) {
        const percent = data.percent || 0;
        progressFill.style.width = percent + '%';
        progressPercent.textContent = Math.round(percent) + '%';
        transferSpeed.textContent = data.speed || '-';
        currentFile.textContent = data.currentFile || t('preparing');
        progressCount.textContent = `\${data.currentIndex}/\${data.total}`;
    }

    function handleComplete(data) {
        updateStatus('completed', t('completedTitle'), t('completedDesc'));
        progressFill.style.width = '100%';
        progressPercent.textContent = '100%';

        setTimeout(() => {
            progressSection.classList.add('hidden');
            updateStatus('connected', t('connectedTitle'), t('connectedDesc'));
        }, 3000);
    }

    function handleError(data) {
        updateStatus('waiting', t('errorTitle'), data.message || '连接发生错误');
        console.error('错误:', data);
    }

    function updateStatus(state, title, desc) {
        statusCard.className = 'status-card ' + state;
        statusTitle.textContent = title;
        statusDesc.textContent = desc;

        const icons = {
            waiting: '⏳',
            connected: '✅',
            transferring: '📥',
            completed: '🎉'
        };
        statusCard.querySelector('.status-icon').textContent = icons[state] || '⏳';
    }

    function addFileToList(filename, status) {
        const item = document.createElement('div');
        item.className = 'file-item ' + status;
        item.innerHTML = `
            <span class="file-icon">\${status === 'success' ? '✅' : '❌'}</span>
            <div class="file-info">
                <div class="file-name">\${filename}</div>
            </div>
        `;
        fileList.appendChild(item);
        fileList.scrollTop = fileList.scrollHeight;
    }

    // 启动连接
    connect();
})();''';
  }
}

String jsonEncode(Object? object) {
  // Simple JSON encoder for basic types
  if (object == null) return 'null';
  if (object is String) return '"${object.replaceAll('"', '\\"')}"';
  if (object is num || object is bool) return object.toString();
  if (object is List) {
    return '[${object.map(jsonEncode).join(',')}]';
  }
  if (object is Map) {
    final entries = object.entries.map((e) => '${jsonEncode(e.key)}:${jsonEncode(e.value)}');
    return '{${entries.join(',')}}';
  }
  return object.toString();
}
