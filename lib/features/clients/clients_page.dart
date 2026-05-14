import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../utils/formatters.dart';

class ClientsPage extends StatelessWidget {
  const ClientsPage({required this.clients, required this.orders, super.key});

  final List<Client> clients;
  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text('客户', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('保留来源、备注和历史订单，方便快速回访。', style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),
          ...clients.map((client) {
            final clientOrders = orders
                .where((order) => order.clientId == client.id)
                .toList();
            final pending = clientOrders.fold<int>(
              0,
              (sum, order) => sum + order.balanceAmount,
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  client.name,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${client.nickname} · ${client.source}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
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
                              '${clientOrders.length} 单',
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(client.note, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _ClientMeta(
                              label: '待收尾款',
                              value: formatCurrency(pending),
                            ),
                          ),
                          Expanded(
                            child: _ClientMeta(
                              label: '最近联系',
                              value: formatDate(client.lastContactAt),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ClientMeta extends StatelessWidget {
  const _ClientMeta({required this.label, required this.value});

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
