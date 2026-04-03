import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/l10n/app_localizations.dart';
import 'data/services/http_server_service.dart';
import 'data/services/websocket_service.dart';
import 'presentation/blocs/connection/connection_bloc.dart';
import 'presentation/blocs/locale/locale_cubit.dart';
import 'presentation/pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 设置首选方向
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const PhotoDropApp());
}

/// PhotoDrop 应用
class PhotoDropApp extends StatelessWidget {
  const PhotoDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<HttpServerService>(
          create: (_) => HttpServerService(),
        ),
        RepositoryProvider<WebSocketService>(
          create: (_) => WebSocketService(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>(
            create: (context) {
              final cubit = LocaleCubit();
              // 设置 WebSocket 服务，用于发送语言变更消息
              cubit.setWebSocketService(context.read<WebSocketService>());
              return cubit;
            },
          ),
          BlocProvider<ConnectionBloc>(
            create: (context) => ConnectionBloc(
              httpServer: context.read<HttpServerService>(),
              webSocket: context.read<WebSocketService>(),
            )..add(const ConnectionInitialize()),
          ),
        ],
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            return MaterialApp(
              title: 'PhotoDrop',
              debugShowCheckedModeBanner: false,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF667EEA),
                  brightness: Brightness.light,
                ),
                useMaterial3: true,
                appBarTheme: const AppBarTheme(
                  centerTitle: true,
                  elevation: 0,
                ),
                elevatedButtonTheme: ElevatedButtonThemeData(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                outlinedButtonTheme: OutlinedButtonThemeData(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              home: const HomePage(),
            );
          },
        ),
      ),
    );
  }
}
