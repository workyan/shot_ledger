import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../data/demo_data.dart';
import '../data/ledger_store.dart';
import '../models/client.dart';
import '../models/ledger_drafts.dart';
import '../models/order.dart';

class LedgerController extends ChangeNotifier {
  LedgerController(this._store);

  final LedgerStore _store;

  final List<Client> _clients = [];
  final List<Order> _orders = [];
  bool _isReady = false;

  UnmodifiableListView<Client> get clients => UnmodifiableListView(_clients);
  UnmodifiableListView<Order> get orders => UnmodifiableListView(_orders);
  bool get isReady => _isReady;
  LedgerStoreSnapshot get snapshot =>
      LedgerStoreSnapshot(clients: [..._clients], orders: [..._orders]);

  Future<void> load() async {
    final snapshot = await _store.load();

    _clients
      ..clear()
      ..addAll(snapshot?.clients ?? DemoData.clients);
    _orders
      ..clear()
      ..addAll(snapshot?.orders ?? DemoData.orders);

    _isReady = true;
    await _persist(notify: true);
  }

  Future<void> addClient(ClientDraft draft) async {
    _clients.insert(
      0,
      Client(
        id: _createId('client'),
        name: draft.name,
        nickname: draft.nickname,
        phone: draft.phone,
        wechat: draft.wechat,
        source: draft.source,
        note: draft.note,
        lastContactAt: draft.lastContactAt,
      ),
    );
    await _persist();
  }

  Future<void> updateClient(String clientId, ClientDraft draft) async {
    final index = _clients.indexWhere((client) => client.id == clientId);
    if (index == -1) {
      return;
    }

    _clients[index] = _clients[index].copyWith(
      name: draft.name,
      nickname: draft.nickname,
      phone: draft.phone,
      wechat: draft.wechat,
      source: draft.source,
      note: draft.note,
      lastContactAt: draft.lastContactAt,
    );
    await _persist();
  }

  Future<void> deleteClient(String clientId) async {
    _clients.removeWhere((client) => client.id == clientId);
    _orders.removeWhere((order) => order.clientId == clientId);
    await _persist();
  }

  Future<void> addOrder(OrderDraft draft) async {
    _orders.add(
      Order(
        id: _createId('order'),
        clientId: draft.clientId,
        title: draft.title,
        serviceType: draft.serviceType,
        location: draft.location,
        shootAt: draft.shootAt,
        deliveryDueAt: draft.deliveryDueAt,
        balanceDueAt: draft.balanceDueAt,
        totalPrice: draft.totalPrice,
        depositAmount: draft.depositAmount,
        paidAmount: draft.paidAmount,
        status: draft.status,
        note: draft.note,
      ),
    );
    await _persist();
  }

  Future<void> updateOrder(String orderId, OrderDraft draft) async {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      return;
    }

    _orders[index] = _orders[index].copyWith(
      clientId: draft.clientId,
      title: draft.title,
      serviceType: draft.serviceType,
      location: draft.location,
      shootAt: draft.shootAt,
      deliveryDueAt: draft.deliveryDueAt,
      balanceDueAt: draft.balanceDueAt,
      totalPrice: draft.totalPrice,
      depositAmount: draft.depositAmount,
      paidAmount: draft.paidAmount,
      status: draft.status,
      note: draft.note,
    );
    await _persist();
  }

  Future<void> deleteOrder(String orderId) async {
    _orders.removeWhere((order) => order.id == orderId);
    await _persist();
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      return;
    }

    _orders[index] = _orders[index].copyWith(status: status);
    await _persist();
  }

  Future<void> recordPayment(String orderId, int amount) async {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      return;
    }

    final order = _orders[index];
    final nextPaidAmount = (order.paidAmount + amount).clamp(
      0,
      order.totalPrice,
    );
    var nextStatus = order.status;

    if (nextPaidAmount >= order.totalPrice &&
        order.status.index < OrderStatus.delivering.index) {
      nextStatus = OrderStatus.confirmed;
    }

    _orders[index] = order.copyWith(
      paidAmount: nextPaidAmount,
      status: nextStatus,
    );
    await _persist();
  }

  Client? clientById(String clientId) {
    for (final client in _clients) {
      if (client.id == clientId) {
        return client;
      }
    }
    return null;
  }

  List<Order> ordersForClient(String clientId) {
    return _orders.where((order) => order.clientId == clientId).toList()
      ..sort((a, b) => a.shootAt.compareTo(b.shootAt));
  }

  String _createId(String prefix) {
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }

  Future<void> importSnapshot(LedgerStoreSnapshot nextSnapshot) async {
    _clients
      ..clear()
      ..addAll(nextSnapshot.clients);
    _orders
      ..clear()
      ..addAll(nextSnapshot.orders);
    await _persist();
  }

  Future<void> resetToDemoData() async {
    _clients
      ..clear()
      ..addAll(DemoData.clients);
    _orders
      ..clear()
      ..addAll(DemoData.orders);
    await _persist();
  }

  Future<void> clearAllData() async {
    _clients.clear();
    _orders.clear();
    await _store.clear();
    notifyListeners();
  }

  Future<void> _persist({bool notify = true}) async {
    await _store.save(clients: _clients, orders: _orders);
    if (notify) {
      notifyListeners();
    }
  }
}
