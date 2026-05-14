import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/client.dart';
import '../models/order.dart';

class LedgerStoreSnapshot {
  const LedgerStoreSnapshot({required this.clients, required this.orders});

  final List<Client> clients;
  final List<Order> orders;

  Map<String, dynamic> toMap() {
    return {
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'clients': clients.map((client) => client.toMap()).toList(),
      'orders': orders.map((order) => order.toMap()).toList(),
    };
  }

  String toJson() => jsonEncode(toMap());

  factory LedgerStoreSnapshot.fromMap(Map<String, dynamic> map) {
    return LedgerStoreSnapshot(
      clients: (map['clients'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(Client.fromMap)
          .toList(),
      orders: (map['orders'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(Order.fromMap)
          .toList(),
    );
  }

  factory LedgerStoreSnapshot.fromJson(String source) =>
      LedgerStoreSnapshot.fromMap(jsonDecode(source) as Map<String, dynamic>);
}

class LedgerStore {
  static const _clientsKey = 'ledger_clients_v1';
  static const _ordersKey = 'ledger_orders_v1';

  Future<LedgerStoreSnapshot?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final rawClients = preferences.getString(_clientsKey);
    final rawOrders = preferences.getString(_ordersKey);

    if (rawClients == null || rawOrders == null) {
      return null;
    }

    final clients = (jsonDecode(rawClients) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Client.fromMap)
        .toList();
    final orders = (jsonDecode(rawOrders) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Order.fromMap)
        .toList();

    return LedgerStoreSnapshot(clients: clients, orders: orders);
  }

  Future<void> save({
    required List<Client> clients,
    required List<Order> orders,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _clientsKey,
      jsonEncode(clients.map((client) => client.toMap()).toList()),
    );
    await preferences.setString(
      _ordersKey,
      jsonEncode(orders.map((order) => order.toMap()).toList()),
    );
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_clientsKey);
    await preferences.remove(_ordersKey);
  }
}
