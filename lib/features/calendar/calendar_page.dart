import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/ledger_ui.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({
    required this.clients,
    required this.orders,
    required this.onOpenOrder,
    super.key,
  });

  final List<Client> clients;
  final List<Order> orders;
  final ValueChanged<Order> onOpenOrder;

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
    final conflictCount = grouped.values
        .where((dayOrders) => dayOrders.length > 1)
        .length;

    return LedgerPageScaffold(
      title: '档期',
      subtitle: '按拍摄日期查看档期、地点与撞单风险。',
      trailing: const LedgerIconBubble(
        icon: Icons.notifications_none_rounded,
        backgroundColor: AppColors.bronzeSoft,
        iconColor: AppColors.bronze,
        size: 54,
      ),
      children: [
        LedgerSection(
          child: Row(
            children: [
              Expanded(
                child: _DateBadge(
                  label: '本周拍摄',
                  value: '${orders.length} 单',
                  icon: Icons.event_available_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateBadge(
                  label: '冲突提醒',
                  value: '$conflictCount 单',
                  icon: Icons.notifications_none_rounded,
                ),
              ),
            ],
          ),
        ),
        ...dates.map((date) {
          final dayOrders = grouped[date]!
            ..sort((a, b) => a.shootAt.compareTo(b.shootAt));
          return LedgerSection(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatDate(date), style: theme.textTheme.titleLarge),
                const SizedBox(height: 14),
                ...dayOrders.indexed.map((entry) {
                  final index = entry.$1;
                  final order = entry.$2;
                  return InkWell(
                    onTap: () => onOpenOrder(order),
                    borderRadius: BorderRadius.circular(18),
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: index == dayOrders.length - 1 ? 0 : 14,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 78,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '${order.shootAt.hour}:${order.shootAt.minute.toString().padLeft(2, '0')}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.accentDeep,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(2, 4, 0, 2),
                              decoration: BoxDecoration(
                                border: index == dayOrders.length - 1
                                    ? null
                                    : const Border(
                                        bottom: BorderSide(
                                          color: AppColors.lineSoft,
                                        ),
                                      ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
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
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    );
  }

  String _clientName(String clientId) {
    return clients.firstWhere((client) => client.id == clientId).nickname;
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.canvasWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.lineSoft),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                Text(value, style: theme.textTheme.headlineSmall),
              ],
            ),
          ),
          LedgerIconBubble(
            icon: icon,
            backgroundColor: AppColors.accentSoft,
            iconColor: AppColors.accentDeep,
            size: 40,
          ),
        ],
      ),
    );
  }
}
