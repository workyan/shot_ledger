import 'package:flutter/material.dart';

import '../../app/ledger_controller.dart';
import '../../app/screenshot_scene.dart';
import '../../models/client.dart';
import '../../models/order.dart';
import '../../services/backup_service.dart';
import '../../services/notification_service.dart';
import '../../services/quote_pdf_service.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/ledger_ui.dart';
import '../calendar/calendar_page.dart';
import '../clients/clients_page.dart';
import '../dashboard/dashboard_page.dart';
import '../orders/orders_page.dart';
import '../shared/ledger_sheets.dart';
import '../shared/ledger_tools_sheets.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.controller,
    required this.backupService,
    required this.notificationService,
    required this.quotePdfService,
    this.screenshotScene,
    super.key,
  });

  final LedgerController controller;
  final BackupService backupService;
  final NotificationService notificationService;
  final QuotePdfService quotePdfService;
  final ScreenshotScene? screenshotScene;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  bool _didOpenScreenshotScene = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleLedgerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _handleLedgerChanged();
      await _openScreenshotSceneIfNeeded();
    });
  }

  @override
  void didUpdateWidget(covariant HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleLedgerChanged);
      widget.controller.addListener(_handleLedgerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleLedgerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = const [
      (
        label: '概览',
        icon: Icons.space_dashboard_outlined,
        selectedIcon: Icons.space_dashboard_rounded,
      ),
      (
        label: '档期',
        icon: Icons.event_note_outlined,
        selectedIcon: Icons.event_note_rounded,
      ),
      (
        label: '订单',
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
      ),
      (
        label: '客户',
        icon: Icons.people_outline_rounded,
        selectedIcon: Icons.people_rounded,
      ),
    ];

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final clients = widget.controller.clients.toList();
        final orders = widget.controller.orders.toList();
        final pages = [
          DashboardPage(
            clients: clients,
            orders: orders,
            onAddOrder: _showAddOrderSheet,
            onRecordPayment: _showPaymentPickerSheet,
            onOpenCalendar: () => _switchTab(1),
            onPreviewQuote: _showQuotePreview,
            onOpenBackupTools: _showBackupManager,
            onOpenReminderCenter: _showReminderCenter,
            onOpenOrder: _showOrderDetailsSheet,
          ),
          CalendarPage(
            clients: clients,
            orders: orders,
            onOpenOrder: _showOrderDetailsSheet,
            onOpenReminderCenter: _showReminderCenter,
          ),
          OrdersPage(
            clients: clients,
            orders: orders,
            onAddOrder: _showAddOrderSheet,
            onOpenOrder: _showOrderDetailsSheet,
          ),
          ClientsPage(
            clients: clients,
            orders: orders,
            onAddClient: _showAddClientSheet,
            onOpenClient: _showClientDetailsSheet,
          ),
        ];

        return Scaffold(
          body: pages[_currentIndex],
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.lineSoft),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: List.generate(destinations.length, (index) {
                    final destination = destinations[index];
                    final selected = index == _currentIndex;

                    return Expanded(
                      child: InkWell(
                        onTap: () => _switchTab(index),
                        borderRadius: BorderRadius.circular(22),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOut,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.accentSoft
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Icon(
                                  selected
                                      ? destination.selectedIcon
                                      : destination.icon,
                                  color: selected
                                      ? AppColors.accentDeep
                                      : AppColors.inkSoft,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                destination.label,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: selected
                                          ? AppColors.accentDeep
                                          : AppColors.inkSoft,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  Future<void> _openScreenshotSceneIfNeeded() async {
    if (_didOpenScreenshotScene || !mounted) {
      return;
    }

    _didOpenScreenshotScene = true;
    final scene = widget.screenshotScene;
    if (scene == null) {
      return;
    }

    switch (scene) {
      case ScreenshotScene.dashboard:
        return;
      case ScreenshotScene.calendar:
        _switchTab(1);
        return;
      case ScreenshotScene.orders:
        _switchTab(2);
        return;
      case ScreenshotScene.clients:
        _switchTab(3);
        return;
      case ScreenshotScene.orderDetail:
        _switchTab(2);
        await Future<void>.delayed(const Duration(milliseconds: 250));
        if (!mounted || widget.controller.orders.isEmpty) {
          return;
        }
        final order = widget.controller.orders.firstWhere(
          (candidate) => candidate.id == 'o2',
          orElse: () => widget.controller.orders.first,
        );
        await _showOrderDetailsSheet(order);
    }
  }

  Future<void> _showAddClientSheet() async {
    await showClientEditorSheet(context, onSubmit: widget.controller.addClient);
  }

  Future<void> _showEditClientSheet(Client client) async {
    await showClientEditorSheet(
      context,
      initialClient: client,
      onSubmit: (draft) => widget.controller.updateClient(client.id, draft),
    );
  }

  Future<void> _showAddOrderSheet([String? preferredClientId]) async {
    if (widget.controller.clients.isEmpty) {
      _showNotice('请先新增客户，再创建订单');
      return;
    }

    await showOrderEditorSheet(
      context,
      clients: widget.controller.clients.toList(),
      preferredClientId: preferredClientId,
      onSubmit: widget.controller.addOrder,
    );
  }

  Future<void> _showEditOrderSheet(Order order) async {
    await showOrderEditorSheet(
      context,
      initialOrder: order,
      clients: widget.controller.clients.toList(),
      onSubmit: (draft) => widget.controller.updateOrder(order.id, draft),
    );
  }

  Future<void> _showPaymentPickerSheet() async {
    final pendingOrders =
        widget.controller.orders
            .where((order) => order.balanceAmount > 0)
            .toList()
          ..sort((a, b) => a.balanceAmount.compareTo(b.balanceAmount));

    if (pendingOrders.isEmpty) {
      _showNotice('当前没有待收款订单');
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _BottomSheetFrame(
          title: '选择待收款订单',
          child: Column(
            children: pendingOrders
                .map(
                  (order) => LedgerSection(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    onTap: () async {
                      Navigator.of(context).pop();
                      await _showPaymentEntrySheet(order);
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${_clientName(order.clientId)} · 待收 ${formatCurrency(order.balanceAmount)}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.inkSoft,
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Future<void> _showPaymentEntrySheet(Order order) async {
    await showPaymentEntrySheet(
      context,
      order: order,
      onSubmit: (amount) => widget.controller.recordPayment(order.id, amount),
    );
  }

  Future<void> _showQuotePreview() async {
    if (widget.controller.orders.isEmpty) {
      _showNotice('还没有订单可生成报价');
      return;
    }

    await showQuotePreviewSheet(
      context,
      orders: widget.controller.orders.toList(),
      clients: widget.controller.clients.toList(),
      onExportQuote: _exportQuotePdf,
    );
  }

  Future<void> _showOrderDetailsSheet(Order order) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _BottomSheetFrame(
          title: order.title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_clientName(order.clientId)} · ${order.serviceType}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              LedgerSection(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: LedgerInfoRow(
                            label: '拍摄时间',
                            value: formatDateTime(order.shootAt),
                          ),
                        ),
                        Expanded(
                          child: LedgerInfoRow(
                            label: '拍摄地点',
                            value: order.location,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: LedgerInfoRow(
                            label: '总价',
                            value: formatCurrency(order.totalPrice),
                          ),
                        ),
                        Expanded(
                          child: LedgerInfoRow(
                            label: '待收',
                            value: formatCurrency(order.balanceAmount),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: LedgerInfoRow(
                            label: '尾款到期',
                            value: formatDate(order.balanceDueAt),
                          ),
                        ),
                        Expanded(
                          child: LedgerInfoRow(
                            label: '交付截止',
                            value: formatDate(order.deliveryDueAt),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text('备注', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              Text(order.note, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.tonal(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _showEditOrderSheet(order);
                    },
                    child: const Text('编辑订单'),
                  ),
                  FilledButton.tonal(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _showPaymentEntrySheet(order);
                    },
                    child: const Text('登记收款'),
                  ),
                  FilledButton.tonal(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _exportQuotePdf(
                        order,
                        widget.controller.clientById(order.clientId)!,
                      );
                    },
                    child: const Text('导出报价'),
                  ),
                  PopupMenuButton<OrderStatus>(
                    onSelected: (status) async {
                      await widget.controller.updateOrderStatus(
                        order.id,
                        status,
                      );
                    },
                    itemBuilder: (context) {
                      return OrderStatus.values
                          .map(
                            (status) => PopupMenuItem<OrderStatus>(
                              value: status,
                              child: Text(status.label),
                            ),
                          )
                          .toList();
                    },
                    child: const _ActionChip(label: '更新状态'),
                  ),
                  InkWell(
                    onTap: () async {
                      final shouldDelete = await _confirmDelete(
                        context,
                        title: '删除订单',
                        message: '删除后无法恢复，确认继续？',
                      );
                      if (shouldDelete && mounted) {
                        await widget.controller.deleteOrder(order.id);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      }
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: const _ActionChip(label: '删除订单', danger: true),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showClientDetailsSheet(Client client) async {
    final clientOrders = widget.controller.ordersForClient(client.id);
    final pendingAmount = clientOrders.fold<int>(
      0,
      (sum, order) => sum + order.balanceAmount,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _BottomSheetFrame(
          title: client.name,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${client.nickname} · ${client.source}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              LedgerSection(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: LedgerInfoRow(
                            label: '手机',
                            value: client.phone,
                          ),
                        ),
                        Expanded(
                          child: LedgerInfoRow(
                            label: '微信',
                            value: client.wechat,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: LedgerInfoRow(
                            label: '历史订单',
                            value: '${clientOrders.length} 单',
                          ),
                        ),
                        Expanded(
                          child: LedgerInfoRow(
                            label: '待收尾款',
                            value: formatCurrency(pendingAmount),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text('客户备注', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              Text(client.note, style: Theme.of(context).textTheme.bodyMedium),
              if (clientOrders.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text('关联订单', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                ...clientOrders
                    .take(3)
                    .map(
                      (order) => LedgerSection(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        onTap: () async {
                          Navigator.of(sheetContext).pop();
                          await _showOrderDetailsSheet(order);
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatDateTime(order.shootAt),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.inkSoft,
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.tonal(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _showEditClientSheet(client);
                    },
                    child: const Text('编辑客户'),
                  ),
                  FilledButton.tonal(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _showAddOrderSheet(client.id);
                    },
                    child: const Text('为 TA 新建订单'),
                  ),
                  InkWell(
                    onTap: () async {
                      final shouldDelete = await _confirmDelete(
                        context,
                        title: '删除客户',
                        message: clientOrders.isEmpty
                            ? '删除后无法恢复，确认继续？'
                            : '该客户下还有 ${clientOrders.length} 笔订单，删除客户会一并删除这些订单，确认继续？',
                      );
                      if (shouldDelete && mounted) {
                        await widget.controller.deleteClient(client.id);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      }
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: const _ActionChip(label: '删除客户', danger: true),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _confirmDelete(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('确认删除'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  String _clientName(String clientId) {
    return widget.controller.clientById(clientId)?.name ?? '未知客户';
  }

  Future<void> _exportQuotePdf(Order order, Client client) async {
    final file = await widget.quotePdfService.exportQuote(
      order: order,
      client: client,
    );
    await widget.quotePdfService.shareQuote(file);
  }

  Future<void> _showBackupManager() async {
    await showBackupManagerSheet(
      context,
      clientCount: widget.controller.clients.length,
      orderCount: widget.controller.orders.length,
      onExportBackup: () async {
        final file = await widget.backupService.exportSnapshot(
          widget.controller.snapshot,
        );
        await widget.backupService.shareBackupFile(file);
      },
      onRestoreBackup: (rawJson) async {
        final snapshot = widget.backupService.importFromRawJson(rawJson);
        await widget.controller.importSnapshot(snapshot);
      },
      onResetDemoData: widget.controller.resetToDemoData,
    );
  }

  Future<void> _showReminderCenter() async {
    final initialSummary = await widget.notificationService
        .getReminderSummary();
    if (!mounted) {
      return;
    }

    await showReminderCenterSheet(
      context,
      initialSummary: initialSummary,
      onRequestPermission: () async {
        await widget.notificationService.requestPermissions();
        await widget.notificationService.syncForLedger(
          orders: widget.controller.orders.toList(),
          clients: widget.controller.clients.toList(),
        );
        return widget.notificationService.getReminderSummary();
      },
      onSyncReminders: () async {
        await widget.notificationService.syncForLedger(
          orders: widget.controller.orders.toList(),
          clients: widget.controller.clients.toList(),
        );
        return widget.notificationService.getReminderSummary();
      },
      onClearReminders: () async {
        await widget.notificationService.clearAll();
        return widget.notificationService.getReminderSummary();
      },
    );
  }

  Future<void> _handleLedgerChanged() async {
    await widget.notificationService.syncForLedger(
      orders: widget.controller.orders.toList(),
      clients: widget.controller.clients.toList(),
    );
  }

  void _showNotice(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _BottomSheetFrame extends StatelessWidget {
  const _BottomSheetFrame({required this.title, required this.child});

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

class _ActionChip extends StatelessWidget {
  const _ActionChip({required this.label, this.danger = false});

  final String label;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: danger ? AppColors.dangerSoft : AppColors.bronzeSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: danger ? AppColors.danger : AppColors.bronze,
        ),
      ),
    );
  }
}
