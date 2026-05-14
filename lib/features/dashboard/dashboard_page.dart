import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../utils/formatters.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({required this.clients, required this.orders, super.key});

  final List<Client> clients;
  final List<Order> orders;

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

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text('收光单', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('接单不乱，档期不撞，尾款不漏。', style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('本月概览', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _MetricCard(label: '本月订单', value: '${orders.length}'),
                      _MetricCard(
                        label: '待收尾款',
                        value: formatCurrency(pendingBalance),
                      ),
                      _MetricCard(label: '本周档期', value: '$thisWeekOrders 单'),
                      _MetricCard(label: '待交付', value: '$pendingDelivery 单'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('快捷操作', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: const [
                      _QuickAction(label: '新建订单', icon: Icons.add_card_rounded),
                      _QuickAction(
                        label: '登记收款',
                        icon: Icons.payments_outlined,
                      ),
                      _QuickAction(
                        label: '查看档期',
                        icon: Icons.calendar_month_outlined,
                      ),
                      _QuickAction(
                        label: '导出报价',
                        icon: Icons.picture_as_pdf_outlined,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('近期安排', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          ...todayOrders
              .take(4)
              .map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      title: Text(
                        order.title,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${formatDateTime(order.shootAt)} · ${_clientName(order.clientId)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFC18F63,
                          ).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          order.status.label,
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  String _clientName(String clientId) {
    return clients.firstWhere((client) => client.id == clientId).name;
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 10),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}
