import '../../models/order.dart';

class DashboardMetrics {
  const DashboardMetrics({
    required this.monthOrderCount,
    required this.weekOrderCount,
    required this.pendingBalance,
    required this.pendingDeliveryCount,
  });

  factory DashboardMetrics.fromOrders(List<Order> orders, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final startOfWeek = _startOfWeek(reference);
    final endOfWeek = startOfWeek.add(const Duration(days: 7));

    return DashboardMetrics(
      monthOrderCount: orders
          .where(
            (order) =>
                order.shootAt.year == reference.year &&
                order.shootAt.month == reference.month,
          )
          .length,
      weekOrderCount: orders.where((order) {
        final shootDate = DateTime(
          order.shootAt.year,
          order.shootAt.month,
          order.shootAt.day,
        );
        return !shootDate.isBefore(startOfWeek) &&
            shootDate.isBefore(endOfWeek);
      }).length,
      pendingBalance: orders.fold<int>(
        0,
        (sum, order) => sum + order.balanceAmount,
      ),
      pendingDeliveryCount: orders
          .where(
            (order) =>
                order.status == OrderStatus.shot ||
                order.status == OrderStatus.delivering,
          )
          .length,
    );
  }

  final int monthOrderCount;
  final int weekOrderCount;
  final int pendingBalance;
  final int pendingDeliveryCount;
}

DateTime _startOfWeek(DateTime date) {
  final normalized = DateTime(date.year, date.month, date.day);
  return normalized.subtract(Duration(days: normalized.weekday - 1));
}
