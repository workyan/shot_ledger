import 'package:flutter_test/flutter_test.dart';
import 'package:shot_ledger/features/dashboard/dashboard_metrics.dart';
import 'package:shot_ledger/models/order.dart';

void main() {
  test('calculates month and week metrics from shoot dates', () {
    final metrics = DashboardMetrics.fromOrders([
      _order(
        id: 'week-1',
        shootAt: DateTime(2026, 5, 11, 10),
        status: OrderStatus.confirmed,
        totalPrice: 2000,
        paidAmount: 500,
      ),
      _order(
        id: 'week-2',
        shootAt: DateTime(2026, 5, 17, 18),
        status: OrderStatus.shot,
        totalPrice: 2800,
        paidAmount: 2800,
      ),
      _order(
        id: 'month-only',
        shootAt: DateTime(2026, 5, 31, 9),
        status: OrderStatus.delivering,
        totalPrice: 3200,
        paidAmount: 1200,
      ),
      _order(
        id: 'other-month',
        shootAt: DateTime(2026, 6, 1, 9),
        status: OrderStatus.waitingDeposit,
        totalPrice: 4000,
        paidAmount: 0,
      ),
    ], now: DateTime(2026, 5, 15, 12));

    expect(metrics.monthOrderCount, 3);
    expect(metrics.weekOrderCount, 2);
    expect(metrics.pendingBalance, 7500);
    expect(metrics.pendingDeliveryCount, 2);
  });
}

Order _order({
  required String id,
  required DateTime shootAt,
  required OrderStatus status,
  required int totalPrice,
  required int paidAmount,
}) {
  return Order(
    id: id,
    clientId: 'client',
    title: 'Test',
    serviceType: '写真',
    location: 'Shanghai',
    shootAt: shootAt,
    deliveryDueAt: shootAt.add(const Duration(days: 7)),
    balanceDueAt: shootAt,
    totalPrice: totalPrice,
    depositAmount: 0,
    paidAmount: paidAmount,
    status: status,
    note: 'note',
  );
}
