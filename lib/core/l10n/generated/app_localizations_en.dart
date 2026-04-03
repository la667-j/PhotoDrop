import 'package:flutter/material.dart';
import '../app_localizations.dart';

class AppLocalizationsEn implements AppLocalizations {
  @override
  Locale get locale => const Locale('en');
  @override
  String get appTitle => 'PhotoDrop';

  @override
  String get appSubtitle => 'Transfer photos to PC quickly';

  @override
  String get cancel => 'Cancel';

  @override
  String get chinese => 'Chinese';

  @override
  String get clear => 'Clear';

  @override
  String get close => 'Close';

  @override
  String get connectedDevices => 'Connected devices';

  @override
  String get copyAddress => 'Address copied';

  @override
  String get deviceName => 'Device name';

  @override
  String get deviceSettings => 'Device Settings';

  @override
  String get done => 'Done';

  @override
  String get english => 'English';

  @override
  String get enterAddressInBrowser => 'Enter the address in PC browser';

  @override
  String get language => 'Language';

  @override
  String get noDeviceConnected => 'No device connected';

  @override
  String get openInBrowser => 'Open in PC browser';

  @override
  String get pleaseSelectDevice => 'Please select a device';

  @override
  String get preparing => 'Preparing...';

  @override
  String get retry => 'Retry';

  @override
  String get sameWifiRequired => 'Ensure phone and PC are on same WiFi';

  @override
  String get save => 'Save';

  @override
  String selectedCount(int count) => 'Selected $count';

  @override
  String get selectPhotos => 'Select Photos';

  @override
  String get selectPhotosTitle => 'Select Photos';

  @override
  String get send => 'Send';

  @override
  String get sendToDevice => 'Send to this device';

  @override
  String get settings => 'Settings';

  @override
  String get startServer => 'Start Server';

  @override
  String get stopServer => 'Stop Server';

  @override
  String get tapToStartServer => 'Tap button to start server';

  @override
  String get transferComplete => 'Transfer complete!';

  @override
  String get transferFailed => 'Transfer failed';

  @override
  String get transferring => 'Transferring...';

  @override
  String secondsAgo(int count) => '${count}s ago';

  @override
  String minutesAgo(int count) => '${count}m ago';

  @override
  String hoursAgo(int count) => '${count}h ago';

  @override
  String get ipAddress => 'IP';

  @override
  String get unknownIP => 'Unknown IP';

  @override
  String get unknownDevice => 'Unknown device';

  @override
  String get waitingForAccept => 'Waiting for PC to accept...';

  @override
  String get waitingForConnection => 'Waiting for PC connection...';

  @override
  String get waitingForDevice => 'Waiting for device...';

  @override
  String get localeName => 'en';

  @override
  String get device => 'Device';

  @override
  String get ready => 'Ready';

  @override
  String get startingServer => 'Starting server...';

  @override
  String get initializing => 'Initializing...';

  @override
  String get checkingNetwork => 'Checking network status';

  @override
  String get tapToStart => 'Tap to start server';

  @override
  String get startingService => 'Starting service...';

  @override
  String get waitingForBrowser => 'Waiting for browser connection...';

  @override
  String get pcConnected => 'PC connected';

  @override
  String get sendAnotherBatch => 'Send another batch';

  @override
  String get back => 'Back';

  @override
  String get error => 'Error';
}
