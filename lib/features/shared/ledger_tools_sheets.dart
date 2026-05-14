import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../services/notification_service.dart';
import '../../widgets/ledger_ui.dart';

Future<void> showBackupManagerSheet(
  BuildContext context, {
  required int clientCount,
  required int orderCount,
  required Future<void> Function() onExportBackup,
  required Future<void> Function(String rawJson) onRestoreBackup,
  required Future<void> Function() onResetDemoData,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _BackupManagerSheet(
        clientCount: clientCount,
        orderCount: orderCount,
        onExportBackup: onExportBackup,
        onRestoreBackup: onRestoreBackup,
        onResetDemoData: onResetDemoData,
      );
    },
  );
}

Future<void> showReminderCenterSheet(
  BuildContext context, {
  required ReminderSummary initialSummary,
  required Future<ReminderSummary> Function() onRequestPermission,
  required Future<ReminderSummary> Function() onSyncReminders,
  required Future<ReminderSummary> Function() onClearReminders,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _ReminderCenterSheet(
        initialSummary: initialSummary,
        onRequestPermission: onRequestPermission,
        onSyncReminders: onSyncReminders,
        onClearReminders: onClearReminders,
      );
    },
  );
}

class _BackupManagerSheet extends StatefulWidget {
  const _BackupManagerSheet({
    required this.clientCount,
    required this.orderCount,
    required this.onExportBackup,
    required this.onRestoreBackup,
    required this.onResetDemoData,
  });

  final int clientCount;
  final int orderCount;
  final Future<void> Function() onExportBackup;
  final Future<void> Function(String rawJson) onRestoreBackup;
  final Future<void> Function() onResetDemoData;

  @override
  State<_BackupManagerSheet> createState() => _BackupManagerSheetState();
}

class _BackupManagerSheetState extends State<_BackupManagerSheet> {
  final _restoreController = TextEditingController();
  bool _isExporting = false;
  bool _isRestoring = false;

  @override
  void dispose() {
    _restoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ToolsSheetFrame(
      title: '备份与恢复',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerSection(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: LedgerInfoRow(
                    label: '当前客户',
                    value: '${widget.clientCount} 位',
                  ),
                ),
                Expanded(
                  child: LedgerInfoRow(
                    label: '当前订单',
                    value: '${widget.orderCount} 单',
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isExporting
                  ? null
                  : () async {
                      setState(() => _isExporting = true);
                      await widget.onExportBackup();
                      if (mounted) {
                        setState(() => _isExporting = false);
                      }
                    },
              child: Text(_isExporting ? '导出中...' : '导出备份文件'),
            ),
          ),
          const SizedBox(height: 20),
          Text('从 JSON 恢复', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            '把备份文件里的 JSON 内容粘贴到下面，可直接恢复本地数据。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _restoreController,
            maxLines: 8,
            decoration: const InputDecoration(hintText: '粘贴备份 JSON 内容'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: _isRestoring
                      ? null
                      : () async {
                          final navigator = Navigator.of(context);
                          final raw = _restoreController.text.trim();
                          if (raw.isEmpty) {
                            _showMessage('请先粘贴备份内容');
                            return;
                          }
                          setState(() => _isRestoring = true);
                          try {
                            await widget.onRestoreBackup(raw);
                            if (!mounted) return;
                            _showMessage('恢复完成');
                            navigator.pop();
                          } catch (_) {
                            _showMessage('备份内容无效，恢复失败');
                          } finally {
                            if (mounted) {
                              setState(() => _isRestoring = false);
                            }
                          }
                        },
                  child: Text(_isRestoring ? '恢复中...' : '恢复数据'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    final shouldReset = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('恢复演示数据'),
                        content: const Text('这会覆盖当前本地数据，确认继续？'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('取消'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('确认'),
                          ),
                        ],
                      ),
                    );
                    if (shouldReset == true) {
                      await widget.onResetDemoData();
                      if (!mounted) return;
                      _showMessage('已恢复为演示数据');
                      navigator.pop();
                    }
                  },
                  child: const Text('恢复演示数据'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ReminderCenterSheet extends StatefulWidget {
  const _ReminderCenterSheet({
    required this.initialSummary,
    required this.onRequestPermission,
    required this.onSyncReminders,
    required this.onClearReminders,
  });

  final ReminderSummary initialSummary;
  final Future<ReminderSummary> Function() onRequestPermission;
  final Future<ReminderSummary> Function() onSyncReminders;
  final Future<ReminderSummary> Function() onClearReminders;

  @override
  State<_ReminderCenterSheet> createState() => _ReminderCenterSheetState();
}

class _ReminderCenterSheetState extends State<_ReminderCenterSheet> {
  late ReminderSummary _summary;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _summary = widget.initialSummary;
  }

  @override
  Widget build(BuildContext context) {
    return _ToolsSheetFrame(
      title: '提醒中心',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerSection(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: LedgerInfoRow(
                    label: '提醒权限',
                    value: _summary.permissionGranted ? '已开启' : '未开启',
                  ),
                ),
                Expanded(
                  child: LedgerInfoRow(
                    label: '已排程提醒',
                    value: '${_summary.pendingRequests.length} 条',
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed: _isLoading
                    ? null
                    : () => _run(widget.onRequestPermission),
                child: const Text('开启提醒权限'),
              ),
              FilledButton.tonal(
                onPressed: _isLoading
                    ? null
                    : () => _run(widget.onSyncReminders),
                child: const Text('重新同步提醒'),
              ),
              FilledButton.tonal(
                onPressed: _isLoading
                    ? null
                    : () => _run(widget.onClearReminders),
                child: const Text('清空提醒'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text('已排程项目', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          if (_summary.pendingRequests.isEmpty)
            Text(
              '还没有已排程的本地提醒。开启权限后，同步会为拍摄、尾款和交付自动建立提醒。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ..._summary.pendingRequests.map(
            (request) => _PendingReminderTile(request: request),
          ),
        ],
      ),
    );
  }

  Future<void> _run(Future<ReminderSummary> Function() action) async {
    setState(() => _isLoading = true);
    final nextSummary = await action();
    if (mounted) {
      setState(() {
        _summary = nextSummary;
        _isLoading = false;
      });
    }
  }
}

class _PendingReminderTile extends StatelessWidget {
  const _PendingReminderTile({required this.request});

  final PendingNotificationRequest request;

  @override
  Widget build(BuildContext context) {
    return LedgerSection(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            request.title ?? '提醒',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            request.body ?? '无内容',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ToolsSheetFrame extends StatelessWidget {
  const _ToolsSheetFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 40, 12, bottomInset + 12),
      child: Material(
        color: Colors.transparent,
        child: LedgerSection(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
