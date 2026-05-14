import 'package:flutter/material.dart';

import '../data/ledger_store.dart';
import 'ledger_controller.dart';
import '../features/shell/home_shell.dart';
import '../theme/app_theme.dart';

class ShotLedgerApp extends StatefulWidget {
  const ShotLedgerApp({super.key});

  @override
  State<ShotLedgerApp> createState() => _ShotLedgerAppState();
}

class _ShotLedgerAppState extends State<ShotLedgerApp> {
  late final LedgerController _controller;
  late final Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _controller = LedgerController(LedgerStore());
    _loadFuture = _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '收光单',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return HomeShell(controller: _controller);
        },
      ),
    );
  }
}
