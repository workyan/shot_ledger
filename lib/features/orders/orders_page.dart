import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/ledger_ui.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({
    required this.clients,
    required this.orders,
    required this.onAddOrder,
    required this.onOpenOrder,
    super.key,
  });

  final List<Client> clients;
  final List<Order> orders;
  final VoidCallback onAddOrder;
  final ValueChanged<Order> onOpenOrder;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  OrderStatus? selectedStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = selectedStatus == null
        ? widget.orders
        : widget.orders
              .where((order) => order.status == selectedStatus)
              .toList();
    final sorted = [...filtered]
      ..sort((a, b) => a.shootAt.compareTo(b.shootAt));

    return LedgerPageScaffold(
      title: '订单',
      subtitle: '查看服务项目、报价、收款与交付状态。',
      trailing: InkWell(
        onTap: widget.onAddOrder,
        borderRadius: BorderRadius.circular(999),
        child: const LedgerIconBubble(
          icon: Icons.add_rounded,
          backgroundColor: AppColors.accentSoft,
          iconColor: AppColors.accentDeep,
          size: 54,
        ),
      ),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChip(
              label: '全部',
              selected: selectedStatus == null,
              onTap: () => setState(() => selectedStatus = null),
            ),
            ...OrderStatus.values.map(
              (status) => _FilterChip(
                label: status.label,
                selected: selectedStatus == status,
                onTap: () => setState(() => selectedStatus = status),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ...sorted.map(
          (order) => LedgerSection(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            onTap: () => widget.onOpenOrder(order),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        order.title,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    _OrderStatusPill(status: order.status),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${_clientName(order.clientId)} · ${order.serviceType} · ${formatDateTime(order.shootAt)}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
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
                        label: '已收',
                        value: formatCurrency(order.paidAmount),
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
                const SizedBox(height: 14),
                Text(
                  '交付截止：${formatDate(order.deliveryDueAt)}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _clientName(String clientId) {
    return widget.clients.firstWhere((client) => client.id == clientId).name;
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.ink
              : AppColors.surface.withValues(alpha: 0.64),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.lineSoft,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: selected ? AppColors.surface : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _OrderStatusPill extends StatelessWidget {
  const _OrderStatusPill({required this.status});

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
