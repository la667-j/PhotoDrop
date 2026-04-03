import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/utils/file_utils.dart';
import '../../data/models/photo_model.dart';
import '../../data/services/http_server_service.dart';
import '../../data/services/websocket_service.dart';
import '../blocs/transfer/transfer_bloc.dart';
import '../blocs/transfer/transfer_event.dart';
import '../blocs/transfer/transfer_state.dart';

/// 传输进度页面
class TransferProgressPage extends StatelessWidget {
  final List<PhotoModel> photos;
  final String? targetDeviceId;

  const TransferProgressPage({
    super.key,
    required this.photos,
    this.targetDeviceId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TransferBloc(
        httpServer: context.read<HttpServerService>(),
        webSocket: context.read<WebSocketService>(),
      )..add(const TransferInitialize())
      ..add(TransferStart(photos, targetDeviceId: targetDeviceId)),
      child: TransferProgressView(
        totalPhotos: photos.length,
        totalSize: photos.fold(0, (sum, p) => sum + p.size),
        photos: photos,
      ),
    );
  }
}

class TransferProgressView extends StatelessWidget {
  final int totalPhotos;
  final int totalSize;
  final List<PhotoModel> photos;

  const TransferProgressView({
    super.key,
    required this.totalPhotos,
    required this.totalSize,
    required this.photos,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transferring),
        automaticallyImplyLeading: false,
        actions: [
          BlocBuilder<TransferBloc, TransferState>(
            builder: (context, state) {
              if (state.isCompleted || state.isFailed || state.isCancelled) {
                return IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<TransferBloc, TransferState>(
        listener: (context, state) {
          if (state.isCompleted) {
            // 显示完成提示
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.transferComplete),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state.isFailed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? l10n.transferFailed),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 状态图标
                _buildStatusIcon(state),
                const SizedBox(height: 24),

                // 状态文字
                _buildStatusText(context, state),
                const SizedBox(height: 32),

                // 进度信息
                if (state.isTransferring) ...[
                  _buildProgressInfo(state),
                  const SizedBox(height: 32),
                ],

                // 统计信息
                _buildStats(context, state),
                const Spacer(),

                // 操作按钮
                _buildActionButtons(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusIcon(TransferState state) {
    IconData icon;
    Color color;

    switch (state.status) {
      case TransferStatus.preparing:
      case TransferStatus.waitingForAccept:
        icon = Icons.hourglass_top;
        color = Colors.orange;
      case TransferStatus.transferring:
        icon = Icons.cloud_upload;
        color = const Color(0xFF667EEA);
      case TransferStatus.completed:
        icon = Icons.check_circle;
        color = Colors.green;
      case TransferStatus.failed:
        icon = Icons.error;
        color = Colors.red;
      case TransferStatus.cancelled:
        icon = Icons.cancel;
        color = Colors.grey;
      default:
        icon = Icons.help;
        color = Colors.grey;
    }

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 60,
        color: color,
      ),
    );
  }

  Widget _buildStatusText(BuildContext context, TransferState state) {
    final l10n = AppLocalizations.of(context)!;
    String title;
    String? subtitle;

    switch (state.status) {
      case TransferStatus.preparing:
        title = l10n.preparing;
        subtitle = null;
      case TransferStatus.waitingForAccept:
        title = l10n.waitingForAccept;
        subtitle = null;
      case TransferStatus.transferring:
        title = l10n.transferring;
        subtitle = state.currentFileName;
      case TransferStatus.completed:
        title = l10n.transferComplete;
        subtitle = null;
      case TransferStatus.failed:
        title = l10n.transferFailed;
        subtitle = state.errorMessage ?? l10n.retry;
      case TransferStatus.cancelled:
        title = l10n.cancel;
        subtitle = null;
      default:
        title = l10n.waitingForDevice;
        subtitle = null;
    }

    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildProgressInfo(TransferState state) {
    return Column(
      children: [
        // 进度条
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: state.progress / 100,
            minHeight: 12,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
          ),
        ),
        const SizedBox(height: 16),

        // 进度详情
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${state.progress.toStringAsFixed(0)}%',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF667EEA),
              ),
            ),
            Text(
              state.fileCountText,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // 速度
        if (state.speed != '-')
          Text(
            '速度: ${state.speed}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
      ],
    );
  }

  Widget _buildStats(BuildContext context, TransferState state) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(l10n.selectedCount(0).replaceAll(RegExp(r'\d+'), ''), '$totalPhotos'),
          _buildStatItem('Size', FileUtils.formatFileSize(totalSize)),
          _buildStatItem('Status', _getStatusText(context, state.status)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _getStatusText(BuildContext context, TransferStatus status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case TransferStatus.preparing:
        return l10n.preparing;
      case TransferStatus.waitingForAccept:
        return l10n.waitingForDevice;
      case TransferStatus.transferring:
        return l10n.transferring;
      case TransferStatus.completed:
        return l10n.done;
      case TransferStatus.failed:
        return l10n.transferFailed;
      case TransferStatus.cancelled:
        return l10n.cancel;
      default:
        return l10n.waitingForDevice;
    }
  }

  Widget _buildActionButtons(BuildContext context, TransferState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.isTransferring || state.isIdle || state.isWaitingForAccept) {
      return ElevatedButton.icon(
        onPressed: () {
          context.read<TransferBloc>().add(const TransferCancel());
          Navigator.of(context).pop();
        },
        icon: const Icon(Icons.cancel),
        label: Text('${l10n.cancel} ${l10n.selectPhotos}'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
      );
    }

    if (state.isCompleted) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              context.read<TransferBloc>().add(const TransferReset());
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.check),
            label: Text(l10n.done),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              context.read<TransferBloc>().add(TransferStart(photos));
            },
            icon: const Icon(Icons.refresh),
            label: Text(l10n.sendAnotherBatch),
          ),
        ],
      );
    }

    if (state.isFailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              context.read<TransferBloc>().add(TransferStart(photos));
            },
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: const Color(0xFF667EEA),
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.back),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

extension on TransferState {
  bool get isWaitingForAccept => status == TransferStatus.waitingForAccept;
}
