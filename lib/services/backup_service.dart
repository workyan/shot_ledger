import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/ledger_store.dart';

class BackupService {
  Future<File> exportSnapshot(LedgerStoreSnapshot snapshot) async {
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final file = File('${directory.path}/shot-ledger-backup-$timestamp.json');
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(snapshot.toMap()));
    return file;
  }

  LedgerStoreSnapshot importFromRawJson(String rawJson) {
    return LedgerStoreSnapshot.fromJson(rawJson);
  }

  Future<void> shareBackupFile(File file) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: '收光单数据备份',
        text: '收光单手动备份文件',
      ),
    );
  }
}
