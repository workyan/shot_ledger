import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/client.dart';
import '../models/order.dart';
import '../utils/formatters.dart';

class ReminderSummary {
  const ReminderSummary({
    required this.permissionGranted,
    required this.pendingRequests,
  });

  final bool permissionGranted;
  final List<PendingNotificationRequest> pendingRequests;
}

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _available = true;
  bool _permissionGranted = false;

  Future<void> initialize() async {
    if (_initialized || !_available) {
      return;
    }

    try {
      tz.initializeTimeZones();
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

      const settings = InitializationSettings(
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (_) {
      _available = false;
    }
  }

  Future<bool> requestPermissions() async {
    await initialize();
    if (!_available) {
      return false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final mac = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    final iosGranted =
        await ios?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
    final macGranted =
        await mac?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
    final androidGranted =
        await android?.requestNotificationsPermission() ?? false;

    if (ios == null && mac == null && android == null) {
      _permissionGranted = false;
      return false;
    }

    _permissionGranted =
        iosGranted ||
        macGranted ||
        androidGranted ||
        await _refreshPermissionStatus();
    return _permissionGranted;
  }

  Future<ReminderSummary> getReminderSummary() async {
    await initialize();
    if (!_available) {
      return const ReminderSummary(
        permissionGranted: false,
        pendingRequests: [],
      );
    }
    await _refreshPermissionStatus();
    final pending = await _plugin.pendingNotificationRequests();
    return ReminderSummary(
      permissionGranted: _permissionGranted,
      pendingRequests: pending,
    );
  }

  Future<void> syncForLedger({
    required List<Order> orders,
    required List<Client> clients,
  }) async {
    await initialize();
    if (!_available || !await _refreshPermissionStatus()) {
      return;
    }

    await _plugin.cancelAll();
    final now = DateTime.now();
    final clientMap = {for (final client in clients) client.id: client};

    for (final order in orders) {
      final clientName = clientMap[order.clientId]?.name ?? '客户';
      final reminderTasks = _buildReminderTasks(order, clientName, now);
      for (final task in reminderTasks) {
        await _plugin.zonedSchedule(
          task.id,
          task.title,
          task.body,
          tz.TZDateTime.from(task.when, tz.local),
          const NotificationDetails(
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
            android: AndroidNotificationDetails(
              'shot_ledger_reminders',
              '账期与档期提醒',
              channelDescription: '摄影订单的拍摄、尾款与交付提醒',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
          payload: order.id,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }
    }
  }

  Future<void> clearAll() async {
    await initialize();
    if (!_available) {
      return;
    }
    await _plugin.cancelAll();
  }

  Future<bool> _refreshPermissionStatus() async {
    if (!_available) {
      _permissionGranted = false;
      return false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      _permissionGranted = (await ios.checkPermissions())?.isEnabled ?? false;
      return _permissionGranted;
    }

    final mac = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (mac != null) {
      _permissionGranted = (await mac.checkPermissions())?.isEnabled ?? false;
      return _permissionGranted;
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      _permissionGranted = await android.areNotificationsEnabled() ?? false;
      return _permissionGranted;
    }

    _permissionGranted = false;
    return false;
  }

  List<_ReminderTask> _buildReminderTasks(
    Order order,
    String clientName,
    DateTime now,
  ) {
    final tasks = <_ReminderTask>[];

    final shootReminder = _normalizeReminderTime(
      DateTime(
        order.shootAt.year,
        order.shootAt.month,
        order.shootAt.day,
        mathMax(8, order.shootAt.hour - 2),
      ),
      now,
    );
    if (shootReminder != null) {
      tasks.add(
        _ReminderTask(
          id: _stableId(order.id, 'shoot'),
          when: shootReminder,
          title: '拍摄提醒',
          body:
              '$clientName 的 ${order.title} 即将开始，时间 ${formatDateTime(order.shootAt)}',
        ),
      );
    }

    if (order.balanceAmount > 0) {
      final balanceReminder = _normalizeReminderTime(
        DateTime(
          order.balanceDueAt.year,
          order.balanceDueAt.month,
          order.balanceDueAt.day,
          10,
        ),
        now,
      );
      if (balanceReminder != null) {
        tasks.add(
          _ReminderTask(
            id: _stableId(order.id, 'balance'),
            when: balanceReminder,
            title: '尾款提醒',
            body:
                '$clientName 的 ${order.title} 今日应收尾款 ${formatCurrency(order.balanceAmount)}',
          ),
        );
      }
    }

    if (order.status != OrderStatus.completed &&
        order.status != OrderStatus.cancelled) {
      final deliveryReminder = _normalizeReminderTime(
        DateTime(
          order.deliveryDueAt.year,
          order.deliveryDueAt.month,
          order.deliveryDueAt.day,
          11,
        ).subtract(const Duration(days: 1)),
        now,
      );
      if (deliveryReminder != null) {
        tasks.add(
          _ReminderTask(
            id: _stableId(order.id, 'delivery'),
            when: deliveryReminder,
            title: '交付提醒',
            body:
                '$clientName 的 ${order.title} 将在 ${formatDate(order.deliveryDueAt)} 截止交付',
          ),
        );
      }
    }

    return tasks;
  }

  DateTime? _normalizeReminderTime(DateTime candidate, DateTime now) {
    if (!candidate.isAfter(now)) {
      return null;
    }
    return candidate;
  }

  int _stableId(String base, String type) {
    return '$base-$type'.hashCode & 0x7fffffff;
  }
}

class _ReminderTask {
  const _ReminderTask({
    required this.id,
    required this.when,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime when;
  final String title;
  final String body;
}

int mathMax(int a, int b) => a > b ? a : b;
