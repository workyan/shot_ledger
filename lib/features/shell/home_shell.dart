import 'package:flutter/material.dart';

import '../../data/demo_data.dart';
import '../calendar/calendar_page.dart';
import '../clients/clients_page.dart';
import '../dashboard/dashboard_page.dart';
import '../orders/orders_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(clients: DemoData.clients, orders: DemoData.orders),
      CalendarPage(clients: DemoData.clients, orders: DemoData.orders),
      OrdersPage(clients: DemoData.clients, orders: DemoData.orders),
      ClientsPage(clients: DemoData.clients, orders: DemoData.orders),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard_rounded),
            label: '概览',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: '档期',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: '订单',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: '客户',
          ),
        ],
      ),
    );
  }
}
