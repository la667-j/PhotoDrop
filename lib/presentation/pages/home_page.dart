import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/l10n/app_localizations.dart';
import '../blocs/connection/connection_bloc.dart' hide ConnState;
import '../blocs/connection/connection_bloc.dart' as conn;
import '../blocs/locale/locale_cubit.dart';
import '../widgets/connection_status_card.dart';
import 'photo_selection_page.dart';

/// 主页
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 标题
              _buildHeader(context),
              const SizedBox(height: 32),

              // 连接状态卡片
              const ConnectionStatusCard(),
              const SizedBox(height: 24),

              // 服务器信息
              Expanded(
                child: _buildServerInfo(context),
              ),

              // 操作按钮
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.wifi_tethering,
                size: 40,
                color: Colors.white,
              ),
            ),
            Positioned(
              right: -8,
              top: -8,
              child: _buildLanguageButton(context),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.appTitle,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          l10n.appSubtitle,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageButton(BuildContext context) {
    final localeCubit = context.read<LocaleCubit>();
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return PopupMenuButton<Locale>(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              locale.languageCode == 'zh' ? '中文' : 'EN',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF667EEA),
              ),
            ),
          ),
          onSelected: (Locale locale) {
            localeCubit.setLocale(locale);
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem(
              value: const Locale('zh'),
              child: Row(
                children: [
                  if (locale.languageCode == 'zh')
                    const Icon(Icons.check, color: Color(0xFF667EEA), size: 18),
                  const SizedBox(width: 8),
                  const Text('中文'),
                ],
              ),
            ),
            PopupMenuItem(
              value: const Locale('en'),
              child: Row(
                children: [
                  if (locale.languageCode == 'en')
                    const Icon(Icons.check, color: Color(0xFF667EEA), size: 18),
                  const SizedBox(width: 8),
                  const Text('English'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// 服务器信息和设备列表
  Widget _buildServerInfo(BuildContext context) {
    return BlocBuilder<ConnectionBloc, conn.ConnState>(
      builder: (context, state) {
        if (!state.isRunning) {
          return _buildStartPrompt(context);
        }

        return Column(
          children: [
            // 服务器地址提示
            _buildServerUrlCard(context, state),
            const SizedBox(height: 24),

            // 已连接设备列表
            Expanded(
              child: _buildDeviceList(context, state),
            ),
          ],
        );
      },
    );
  }

  /// 服务器地址卡片
  Widget _buildServerUrlCard(BuildContext context, conn.ConnState state) {
    final l10n = AppLocalizations.of(context)!;
    final serverUrl = state.serverUrl;
    if (serverUrl == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.computer,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.openInBrowser,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: serverUrl));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.copyAddress),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            serverUrl,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.copy,
                          color: Colors.white70,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 设备列表
  Widget _buildDeviceList(BuildContext context, conn.ConnState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.devices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.computer_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              l10n.waitingForConnection,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.enterAddressInBrowser,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            '${l10n.connectedDevices} (${state.devices.length})',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: state.devices.length,
            itemBuilder: (context, index) {
              final device = state.devices[index];
              final isSelected = state.selectedDeviceId == device.id;

              return Card(
                elevation: isSelected ? 2 : 0,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: isSelected
                      ? const BorderSide(
                          color: Color(0xFF667EEA),
                          width: 2,
                        )
                      : BorderSide(color: Colors.grey[200]!),
                ),
                child: InkWell(
                  onTap: () {
                    context.read<ConnectionBloc>().add(
                      ConnectionSelectDevice(device.id),
                    );
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF667EEA).withValues(alpha: 0.1)
                                : Colors.grey[100],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.computer,
                            size: 20,
                            color: isSelected
                                ? const Color(0xFF667EEA)
                                : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                device.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? const Color(0xFF667EEA)
                                      : Colors.grey[800],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${device.ipAddress ?? l10n.unknownIP} · ${_formatTime(context, device.connectedAt)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF667EEA).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l10n.sendToDevice,
                              style: const TextStyle(
                                color: Color(0xFF667EEA),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatTime(BuildContext context, DateTime time) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inSeconds < 60) {
      return l10n.secondsAgo(diff.inSeconds);
    } else if (diff.inMinutes < 60) {
      return l10n.minutesAgo(diff.inMinutes);
    } else {
      return l10n.hoursAgo(diff.inHours);
    }
  }

  Widget _buildStartPrompt(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.touch_app,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.tapToStartServer,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.sameWifiRequired,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ConnectionBloc, conn.ConnState>(
      builder: (context, state) {
        // 必须选中设备才能发送
        final bool canSelectPhotos = state.isRunning && state.hasSelectedDevice;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!state.isRunning)
              ElevatedButton.icon(
                onPressed: () {
                  context.read<ConnectionBloc>().add(
                    const ConnectionStartServer(),
                  );
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.startServer),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF667EEA),
                  foregroundColor: Colors.white,
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: canSelectPhotos
                    ? () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PhotoSelectionPage(),
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.photo_library),
                label: Text(
                  state.devices.isEmpty
                      ? l10n.waitingForDevice
                      : state.hasSelectedDevice
                          ? l10n.selectPhotos
                          : l10n.pleaseSelectDevice,
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF667EEA),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey[300],
                ),
              ),
            if (state.isRunning) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  context.read<ConnectionBloc>().add(
                    const ConnectionStopServer(),
                  );
                },
                icon: const Icon(Icons.stop),
                label: Text(l10n.stopServer),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
