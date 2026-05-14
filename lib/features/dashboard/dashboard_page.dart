import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/ledger_ui.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    required this.clients,
    required this.orders,
    required this.onAddOrder,
    required this.onRecordPayment,
    required this.onOpenCalendar,
    required this.onPreviewQuote,
    required this.onOpenBackupTools,
    required this.onOpenReminderCenter,
    required this.onOpenOrder,
    super.key,
  });

  final List<Client> clients;
  final List<Order> orders;
  final VoidCallback onAddOrder;
  final VoidCallback onRecordPayment;
  final VoidCallback onOpenCalendar;
  final VoidCallback onPreviewQuote;
  final VoidCallback onOpenBackupTools;
  final VoidCallback onOpenReminderCenter;
  final ValueChanged<Order> onOpenOrder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendingBalance = orders.fold<int>(
      0,
      (sum, order) => sum + order.balanceAmount,
    );
    final thisWeekOrders = orders
        .where((order) => order.shootAt.day <= 20)
        .length;
    final pendingDelivery = orders
        .where(
          (order) =>
              order.status == OrderStatus.shot ||
              order.status == OrderStatus.delivering,
        )
        .length;
    final todayOrders = [...orders]
      ..sort((a, b) => a.shootAt.compareTo(b.shootAt));

    return LedgerPageScaffold(
      title: '收光单',
      subtitle: '接单不乱，档期不撞，尾款不漏。',
      trailing: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF4E2), Color(0xFFFFE2B8)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.22),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Icon(
          Icons.payments_rounded,
          color: AppColors.accentDeep,
          size: 30,
        ),
      ),
      children: [
        LedgerSection(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = (constraints.maxWidth - 12) / 2;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LedgerSectionHeading(title: '本月概览'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      LedgerMetricTile(
                        width: tileWidth,
                        label: '本月订单',
                        value: '${orders.length}',
                        icon: Icons.receipt_long_rounded,
                        tint: AppColors.bronzeSoft,
                        iconColor: AppColors.bronze,
                      ),
                      LedgerMetricTile(
                        width: tileWidth,
                        label: '待收尾款',
                        value: formatCurrency(pendingBalance),
                        icon: Icons.account_balance_wallet_rounded,
                        tint: AppColors.leafSoft,
                        iconColor: AppColors.leaf,
                      ),
                      LedgerMetricTile(
                        width: tileWidth,
                        label: '本周档期',
                        value: '$thisWeekOrders 单',
                        icon: Icons.calendar_month_rounded,
                        tint: AppColors.skySoft,
                        iconColor: AppColors.sky,
                      ),
                      LedgerMetricTile(
                        width: tileWidth,
                        label: '待交付',
                        value: '$pendingDelivery 单',
                        icon: Icons.local_shipping_rounded,
                        tint: AppColors.grapeSoft,
                        iconColor: AppColors.grape,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        LedgerSection(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = (constraints.maxWidth - 12) / 2;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LedgerSectionHeading(title: '快捷操作'),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: tileWidth,
                        child: LedgerActionTile(
                          label: '新建订单',
                          caption: '快速创建新订单',
                          icon: Icons.add_card_rounded,
                          onTap: onAddOrder,
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: LedgerActionTile(
                          label: '登记收款',
                          caption: '记录收款明细',
                          icon: Icons.wallet_rounded,
                          onTap: onRecordPayment,
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: LedgerActionTile(
                          label: '查看档期',
                          caption: '管理日程安排',
                          icon: Icons.event_note_rounded,
                          onTap: onOpenCalendar,
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: LedgerActionTile(
                          label: '导出报价',
                          caption: '生成报价单',
                          icon: Icons.article_outlined,
                          onTap: onPreviewQuote,
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: LedgerActionTile(
                          label: '备份数据',
                          caption: '导出或恢复本地数据',
                          icon: Icons.backup_table_rounded,
                          onTap: onOpenBackupTools,
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: LedgerActionTile(
                          label: '提醒中心',
                          caption: '同步拍摄与账期提醒',
                          icon: Icons.notifications_active_outlined,
                          onTap: onOpenReminderCenter,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(child: Text('近期安排', style: theme.textTheme.titleLarge)),
              Text('全部', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        ...todayOrders
            .take(4)
            .map(
              (order) => LedgerSection(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(18),
                onTap: () => onOpenOrder(order),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            order.title,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        _StatusPill(status: order.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${formatDateTime(order.shootAt)} · ${_clientName(order.clientId)}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(order.location, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  String _clientName(String clientId) {
    return clients.firstWhere((client) => client.id == clientId).name;
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      OrderStatus.waitingDeposit => (
        AppColors.accentSoft,
        AppColors.accentDeep,
      ),
      OrderStatus.confirmed => (AppColors.successSoft, AppColors.success),
      OrderStatus.shot => (AppColors.accentSoft, AppColors.accentDeep),
      OrderStatus.delivering => (AppColors.skySoft, AppColors.sky),
      OrderStatus.completed => (AppColors.leafSoft, AppColors.leaf),
      OrderStatus.cancelled => (AppColors.dangerSoft, AppColors.danger),
      OrderStatus.inquiry => (AppColors.bronzeSoft, AppColors.bronze),
    };

    return LedgerPill(
      label: status.label,
      backgroundColor: tone.$1,
      foregroundColor: tone.$2,
    );
  }
}
