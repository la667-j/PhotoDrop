# PhotoDrop

[English](README_EN.md) | 中文

手机向电脑快速传输照片工具，无需安装任何软件，通过浏览器即可完成传输。

## 功能特点

- 📱 **无需安装**：电脑端无需安装任何软件，浏览器即可接收
- 🌐 **跨平台**：支持 Windows、Mac、Linux 等任何有浏览器的设备
- 🔒 **本地传输**：照片通过局域网传输，不经过互联网，保护隐私
- 🏷️ **设备别名**：可为电脑设置自定义名称，方便识别
- 🌍 **多语言**：支持中文和英文界面切换
- 📡 **多设备**：支持同时连接多台电脑，选择发送目标

## 使用方法

### 1. 启动服务器
在手机上打开应用，点击"启动服务器"按钮

<img src="example/begin-CN.jpg" width="300" />

### 2. 连接电脑
在电脑浏览器中输入手机上显示的地址（如 `http://192.168.2.254:8080`）

<img src="example/connect-CN.jpg" width="300" />

### 3. 设置设备名称（可选）
在电脑网页上点击 ⚙️ 设置按钮，自定义设备名称以便识别

### 4. 选择照片发送
在手机上点击"选择照片发送"，选择要传输的照片，点击发送

<img src="example/select-CN.jpg" width="300" />

### 5. 接收完成
电脑浏览器会自动下载照片到默认下载文件夹

<img src="example/success-CN.jpg" width="300" />

### 6. 电脑端接收
电脑浏览器实时显示接收进度，完成后自动下载

<img src="example/web-CN.jpg" width="300" />

## 技术架构

- **移动端**：Flutter 3.19+
- **HTTP 服务**：shelf + shelf_router
- **WebSocket**：实时信令通信
- **状态管理**：flutter_bloc

## 开发环境

```bash
# 克隆项目
git clone <repository-url>
cd photodrop

# 安装依赖
flutter pub get

# 运行应用
flutter run

# 构建
flutter build apk          # Android
flutter build ios          # iOS
```

## 权限说明

### Android
- `INTERNET`: 网络通信
- `READ_EXTERNAL_STORAGE` / `READ_MEDIA_IMAGES`: 读取相册

### iOS
- `NSPhotoLibraryUsageDescription`: 访问相册
- `NSLocalNetworkUsageDescription`: 本地网络通信

## 许可证

MIT License
