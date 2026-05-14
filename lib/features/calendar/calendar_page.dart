import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/order.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/ledger_ui.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    required this.clients,
    required this.orders,
    required this.onOpenOrder,
    required this.onOpenReminderCenter,
    super.key,
  });

  final List<Client> clients;
  final List<Order> orders;
  final ValueChanged<Order> onOpenOrder;
  final VoidCallback onOpenReminderCenter;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

enum _CalendarFilter { all, today, thisWeek, conflicts }

class _CalendarPageState extends State<CalendarPage> {
  _CalendarFilter _selectedFilter = _CalendarFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grouped = <DateTime, List<Order>>{};

    for (final order in widget.orders) {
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
    final filteredDates = dates.where((date) {
      final dayOrders = grouped[date]!;
      return switch (_selectedFilter) {
        _CalendarFilter.all => true,
        _CalendarFilter.today => _isSameDay(date, DateTime.now()),
        _CalendarFilter.thisWeek => _isInThisWeek(date),
        _CalendarFilter.conflicts => dayOrders.length > 1,
      };
    }).toList();

    return LedgerPageScaffold(
      title: '档期',
      subtitle: '按拍摄日期查看档期、地点与撞单风险。',
      trailing: InkWell(
        onTap: widget.onOpenReminderCenter,
        borderRadius: BorderRadius.circular(999),
        child: const LedgerIconBubble(
          icon: Icons.notifications_none_rounded,
          backgroundColor: AppColors.bronzeSoft,
          iconColor: AppColors.bronze,
          size: 54,
        ),
      ),
      children: [
        LedgerSection(
          child: Row(
            children: [
              Expanded(
                child: _DateBadge(
                  label: '本周拍摄',
                  value:
                      '${widget.orders.where((order) => _isInThisWeek(order.shootAt)).length} 单',
                  icon: Icons.event_available_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateBadge(
                  label: '冲突提醒',
                  value: '$conflictCount 天',
                  icon: Icons.notifications_none_rounded,
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChip(
              label: '全部',
              selected: _selectedFilter == _CalendarFilter.all,
              onTap: () =>
                  setState(() => _selectedFilter = _CalendarFilter.all),
            ),
            _FilterChip(
              label: '今天',
              selected: _selectedFilter == _CalendarFilter.today,
              onTap: () =>
                  setState(() => _selectedFilter = _CalendarFilter.today),
            ),
            _FilterChip(
              label: '本周',
              selected: _selectedFilter == _CalendarFilter.thisWeek,
              onTap: () =>
                  setState(() => _selectedFilter = _CalendarFilter.thisWeek),
            ),
            _FilterChip(
              label: '冲突日',
              selected: _selectedFilter == _CalendarFilter.conflicts,
              onTap: () =>
                  setState(() => _selectedFilter = _CalendarFilter.conflicts),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (filteredDates.isEmpty)
          LedgerSection(
            child: Text('当前筛选下没有档期安排。', style: theme.textTheme.bodyMedium),
          ),
        ...filteredDates.map((date) {
          final dayOrders = grouped[date]!
            ..sort((a, b) => a.shootAt.compareTo(b.shootAt));
          final hasConflict = dayOrders.length > 1;
          return LedgerSection(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatDate(date),
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (hasConflict)
                      const LedgerPill(
                        label: '可能撞单',
                        backgroundColor: AppColors.dangerSoft,
                        foregroundColor: AppColors.danger,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                ...dayOrders.indexed.map((entry) {
                  final index = entry.$1;
                  final order = entry.$2;
                  return InkWell(
                    onTap: () => widget.onOpenOrder(order),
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
                              color: hasConflict
                                  ? AppColors.dangerSoft
                                  : AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '${order.shootAt.hour}:${order.shootAt.minute.toString().padLeft(2, '0')}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: hasConflict
                                    ? AppColors.danger
                                    : AppColors.accentDeep,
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
    return widget.clients
        .firstWhere((client) => client.id == clientId)
        .nickname;
  }

  bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }

  bool _isInThisWeek(DateTime date) {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final end = start.add(const Duration(days: 7));
    final target = DateTime(date.year, date.month, date.day);
    return !target.isBefore(start) && target.isBefore(end);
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
