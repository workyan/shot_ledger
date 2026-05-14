import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../utils/formatters.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({required this.clients, required this.orders, super.key});

  final List<Client> clients;
  final List<Order> orders;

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

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text('订单', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('查看服务项目、报价、收款与交付状态。', style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('全部'),
                selected: selectedStatus == null,
                onSelected: (_) => setState(() => selectedStatus = null),
              ),
              ...OrderStatus.values.map(
                (status) => ChoiceChip(
                  label: Text(status.label),
                  selected: selectedStatus == status,
                  onSelected: (_) => setState(() => selectedStatus = status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...sorted.map(
            (order) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.title,
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.secondary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              order.status.label,
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${_clientName(order.clientId)} · ${order.serviceType} · ${formatDateTime(order.shootAt)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _OrderMeta(
                              label: '总价',
                              value: formatCurrency(order.totalPrice),
                            ),
                          ),
                          Expanded(
                            child: _OrderMeta(
                              label: '已收',
                              value: formatCurrency(order.paidAmount),
                            ),
                          ),
                          Expanded(
                            child: _OrderMeta(
                              label: '待收',
                              value: formatCurrency(order.balanceAmount),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '交付截止：${formatDate(order.deliveryDueAt)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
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
    return widget.clients.firstWhere((client) => client.id == clientId).name;
  }
}

class _OrderMeta extends StatelessWidget {
  const _OrderMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 6),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
