import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../utils/formatters.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({required this.clients, required this.orders, super.key});

  final List<Client> clients;
  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grouped = <DateTime, List<Order>>{};

    for (final order in orders) {
      final key = DateTime(
        order.shootAt.year,
        order.shootAt.month,
        order.shootAt.day,
      );
      grouped.putIfAbsent(key, () => []).add(order);
    }

    final dates = grouped.keys.toList()..sort();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text('档期', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('按拍摄日期查看档期、地点与撞单风险。', style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: _DateBadge(
                      label: '本周拍摄',
                      value: '${orders.length} 单',
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: _DateBadge(label: '冲突提醒', value: '0 单'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...dates.map((date) {
            final dayOrders = grouped[date]!
              ..sort((a, b) => a.shootAt.compareTo(b.shootAt));
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(formatDate(date), style: theme.textTheme.titleLarge),
                      const SizedBox(height: 14),
                      ...dayOrders.map(
                        (order) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 72,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.secondary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  '${order.shootAt.hour}:${order.shootAt.minute.toString().padLeft(2, '0')}',
                                  style: theme.textTheme.labelLarge,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.title,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_clientName(order.clientId)} · ${order.location}',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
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

  String _clientName(String clientId) {
    return clients.firstWhere((client) => client.id == clientId).nickname;
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
