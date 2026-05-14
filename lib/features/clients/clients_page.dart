import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/ledger_ui.dart';

class ClientsPage extends StatelessWidget {
  const ClientsPage({
    required this.clients,
    required this.orders,
    required this.onAddClient,
    required this.onOpenClient,
    super.key,
  });

  final List<Client> clients;
  final List<Order> orders;
  final VoidCallback onAddClient;
  final ValueChanged<Client> onOpenClient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LedgerPageScaffold(
      title: '客户',
      subtitle: '保留来源、备注和历史订单，方便快速回访。',
      trailing: InkWell(
        onTap: onAddClient,
        borderRadius: BorderRadius.circular(999),
        child: const LedgerIconBubble(
          icon: Icons.add_rounded,
          backgroundColor: AppColors.bronzeSoft,
          iconColor: AppColors.bronze,
          size: 54,
        ),
      ),
      children: [
        ...clients.map((client) {
          final clientOrders = orders
              .where((order) => order.clientId == client.id)
              .toList();
          final pending = clientOrders.fold<int>(
            0,
            (sum, order) => sum + order.balanceAmount,
          );

          return LedgerSection(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            onTap: () => onOpenClient(client),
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
                          Text(client.name, style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '${client.nickname} · ${client.source}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    LedgerPill(
                      label: '${clientOrders.length} 单',
                      backgroundColor: AppColors.bronzeSoft,
                      foregroundColor: AppColors.bronze,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(client.note, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: LedgerInfoRow(
                        label: '待收尾款',
                        value: formatCurrency(pending),
                      ),
                    ),
                    Expanded(
                      child: LedgerInfoRow(
                        label: '最近联系',
                        value: formatDate(client.lastContactAt),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
