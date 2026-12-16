import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/food.dart';
import '../localization/strings.dart';

class Reminders {
  final plugin = FlutterLocalNotificationsPlugin();
  bool ready = false;
  Future<void> init() async {
    if (ready) return;
    ready =
        await plugin.initialize(
          const InitializationSettings(
            android: AndroidInitializationSettings('ic_leaf'),
          ),
        ) ??
        false;
    if (!ready) throw StateError('Notification setup failed');
  }

  Future<bool> permission() async {
    await init();
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  Future<void> sync(
    List<Food> foods,
    Strings t,
    int days,
    int minutes, {
    required bool enabled,
  }) async {
    await init();
    await plugin.cancelAll();
    if (!enabled) return;
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (await android?.areNotificationsEnabled() != true) {
      throw StateError('Notifications disabled');
    }
    for (final food in foods) {
      final date = food.expires;
      final local = DateTime(
        date.year,
        date.month,
        date.day - days,
        minutes ~/ 60,
        minutes % 60,
      );
      if (!local.isAfter(DateTime.now())) continue;
      // Convert the device's local wall time to the same instant in UTC.
      await plugin.zonedSchedule(
        food.id!,
        t('soon'),
        t.reminder(food.name, days),
        tz.TZDateTime.from(local, tz.UTC),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'expiry',
            t('reminders'),
            importance: Importance.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
