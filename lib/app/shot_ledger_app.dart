import 'package:flutter/material.dart';

import '../features/shell/home_shell.dart';
import '../theme/app_theme.dart';

class ShotLedgerApp extends StatelessWidget {
  const ShotLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '收光单',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeShell(),
    );
  }
}
