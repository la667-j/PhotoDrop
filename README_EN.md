# PhotoDrop

English | [中文](README.md)

Transfer photos from phone to PC quickly. No software installation required on PC, just use a browser.

## Features

- 📱 **No Installation**: PC doesn't need any software, just a browser
- 🌐 **Cross-Platform**: Supports Windows, Mac, Linux, or any device with a browser
- 🔒 **Local Transfer**: Photos transfer over LAN, not internet, protecting privacy
- 🏷️ **Device Aliases**: Set custom names for PCs for easy identification
- 🌍 **Multi-Language**: Supports Chinese and English interface switching
- 📡 **Multi-Device**: Connect multiple PCs and choose which one to send to

## Usage

### 1. Start Server
Open the app on your phone and tap "Start Server"

<img src="example/begin.jpg" width="300" />

### 2. Connect PC
Enter the address shown on your phone (e.g., `http://192.168.2.254:8080`) in your PC browser

<img src="example/connect.jpg" width="300" />

### 3. Set Device Name (Optional)
Click the ⚙️ settings button on the PC webpage to customize the device name for easy identification

### 4. Select Photos
Tap "Select Photos" on your phone, choose the photos to transfer, and tap send

<img src="example/select.jpg" width="300" />

### 5. Receive Complete
The PC browser will automatically download photos to the default downloads folder

<img src="example/success.jpg" width="300" />

### 6. PC Web Interface
The PC browser shows real-time progress and auto-downloads when complete

<img src="example/web.jpg" width="300" />

## Tech Stack

- **Mobile**: Flutter 3.19+
- **HTTP Server**: shelf + shelf_router
- **WebSocket**: Real-time bidirectional communication
- **State Management**: flutter_bloc

## Development

```bash
# Clone repository
git clone <repository-url>
cd photodrop

# Install dependencies
flutter pub get

# Run app
flutter run

# Build
flutter build apk          # Android
flutter build ios          # iOS
```

## Permissions

### Android
- `INTERNET`: Network communication
- `READ_EXTERNAL_STORAGE` / `READ_MEDIA_IMAGES`: Read photo gallery

### iOS
- `NSPhotoLibraryUsageDescription`: Access photo gallery
- `NSLocalNetworkUsageDescription`: Local network communication

## License

MIT License
