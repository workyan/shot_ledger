import 'dart:async';

import 'package:flutter/material.dart';

import '../data/ledger_store.dart';
import '../services/backup_service.dart';
import '../services/notification_service.dart';
import '../services/quote_pdf_service.dart';
import 'ledger_controller.dart';
import 'screenshot_scene.dart';
import '../features/shell/home_shell.dart';
import '../theme/app_theme.dart';

class ShotLedgerApp extends StatefulWidget {
  const ShotLedgerApp({super.key});

  @override
  State<ShotLedgerApp> createState() => _ShotLedgerAppState();
}

class _ShotLedgerAppState extends State<ShotLedgerApp> {
  late final LedgerController _controller;
  late final BackupService _backupService;
  late final NotificationService _notificationService;
  late final QuotePdfService _quotePdfService;
  late final Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _controller = LedgerController(LedgerStore());
    _backupService = BackupService();
    _notificationService = NotificationService();
    _quotePdfService = QuotePdfService();
    _loadFuture = _bootstrap();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    unawaited(_notificationService.initialize());
    await _controller.load();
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

          return HomeShell(
            controller: _controller,
            backupService: _backupService,
            notificationService: _notificationService,
            quotePdfService: _quotePdfService,
            screenshotScene: screenshotScene,
          );
        },
      ),
    );
  }
}
