import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated/app_localizations_en.dart';
import 'generated/app_localizations_zh.dart';

abstract class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  String get localeName => locale.languageCode;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('zh'),
    Locale('en'),
  ];

  String get appTitle;
  String get appSubtitle;
  String get startServer;
  String get stopServer;
  String get selectPhotos;
  String get sendToDevice;
  String get waitingForDevice;
  String get pleaseSelectDevice;
  String get connectedDevices;
  String get openInBrowser;
  String get copyAddress;
  String get waitingForConnection;
  String get enterAddressInBrowser;
  String get tapToStartServer;
  String get sameWifiRequired;
  String get selectPhotosTitle;
  String get clear;
  String get send;
  String selectedCount(int count);
  String get transferring;
  String get transferComplete;
  String get transferFailed;
  String get waitingForAccept;
  String get preparing;
  String get cancel;
  String get retry;
  String get done;
  String get settings;
  String get language;
  String get chinese;
  String get english;
  String get deviceSettings;
  String get deviceName;
  String get save;
  String get close;
  String get unknownDevice;
  String get noDeviceConnected;
  String get device;
  String get ready;
  String get startingServer;
  String get initializing;
  String get checkingNetwork;
  String get tapToStart;
  String get startingService;
  String get waitingForBrowser;
  String get pcConnected;
  String get sendAnotherBatch;
  String get back;
  String get error;
  String secondsAgo(int count);
  String minutesAgo(int count);
  String hoursAgo(int count);
  String get ipAddress;
  String get unknownIP;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return _lookupAppLocalizations(locale);
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

Future<AppLocalizations> _lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'en':
      return Future.value(AppLocalizationsEn());
    case 'zh':
      return Future.value(AppLocalizationsZh());
    default:
      return Future.value(AppLocalizationsZh());
  }
}
