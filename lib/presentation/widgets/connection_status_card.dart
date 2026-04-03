import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/connection/connection_bloc.dart' hide ConnState;
import '../blocs/connection/connection_bloc.dart' as conn;

/// 连接状态卡片
class ConnectionStatusCard extends StatelessWidget {
  const ConnectionStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectionBloc, conn.ConnState>(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _getBackgroundColor(state.status),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _buildStatusIcon(state.status),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getStatusTitle(state),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getStatusSubtitle(state),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              if (state.connectedClients > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${state.connectedClients}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusIcon(ConnectionStatus status) {
    IconData icon;
    Color color;

    switch (status) {
      case ConnectionStatus.initial:
      case ConnectionStatus.initializing:
        icon = Icons.hourglass_empty;
        color = Colors.grey;
      case ConnectionStatus.ready:
        icon = Icons.wifi;
        color = Colors.blue;
      case ConnectionStatus.starting:
        icon = Icons.settings;
        color = Colors.orange;
      case ConnectionStatus.waiting:
        icon = Icons.pending;
        color = Colors.amber;
      case ConnectionStatus.connected:
        icon = Icons.check_circle;
        color = Colors.green;
      case ConnectionStatus.error:
        icon = Icons.error;
        color = Colors.red;
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color),
    );
  }

  Color _getBackgroundColor(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.connected:
        return Colors.green.withValues(alpha: 0.1);
      case ConnectionStatus.error:
        return Colors.red.withValues(alpha: 0.1);
      case ConnectionStatus.waiting:
        return Colors.amber.withValues(alpha: 0.1);
      default:
        return Colors.grey.withValues(alpha: 0.1);
    }
  }

  String _getStatusTitle(conn.ConnState state) {
    switch (state.status) {
      case ConnectionStatus.initial:
      case ConnectionStatus.initializing:
        return '正在初始化...';
      case ConnectionStatus.ready:
        return '准备就绪';
      case ConnectionStatus.starting:
        return '正在启动...';
      case ConnectionStatus.waiting:
        return '等待连接';
      case ConnectionStatus.connected:
        return '已连接';
      case ConnectionStatus.error:
        return '出错了';
    }
  }

  String _getStatusSubtitle(conn.ConnState state) {
    switch (state.status) {
      case ConnectionStatus.initial:
      case ConnectionStatus.initializing:
        return '正在检查网络状态';
      case ConnectionStatus.ready:
        return state.ipAddress != null
            ? 'IP: ${state.ipAddress}'
            : '点击启动服务器';
      case ConnectionStatus.starting:
        return '正在启动服务';
      case ConnectionStatus.waiting:
        return '等待电脑端连接';
      case ConnectionStatus.connected:
        return state.lastConnectedUserAgent ?? '电脑已连接';
      case ConnectionStatus.error:
        return state.errorMessage ?? '发生错误';
    }
  }
}
