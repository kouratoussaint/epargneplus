import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../features/projects/domain/project.dart';
import 'reminder_planner.dart';

/// Rappels locaux Android : alarmes inexactes (pas de permission d'alarme exacte),
/// canal dédié, contenu masqué sur l'écran verrouillé, aucun service permanent.
class ReminderService {
  ReminderService();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final StreamController<String?> _taps = StreamController.broadcast();
  bool _ready = false;
  String timezoneId = 'UTC';

  Stream<String?> get taps => _taps.stream;

  static const channelId = 'epargne_rappels';

  Future<String?> init() async {
    if (_ready) return null;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      timezoneId = info.identifier;
      tz.setLocalLocation(tz.getLocation(timezoneId));
    } on Object {
      tz.setLocalLocation(tz.UTC);
      timezoneId = 'UTC';
    }
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('ic_stat_epargne')),
      onDidReceiveNotificationResponse: (r) => _taps.add(r.payload),
    );
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        'Rappels d’épargne',
        description: 'Rappels locaux des échéances que vous avez planifiées.',
        importance: Importance.defaultImportance,
        sound: RawResourceAndroidNotificationSound('reminder'),
      ),
    );
    _ready = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) return launch!.notificationResponse?.payload;
    return null;
  }

  /// Demandée uniquement lorsque l'utilisateur active un rappel (Android 13+).
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<bool> enabled() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.areNotificationsEnabled() ?? false;
  }

  /// Réconciliation après commit, au lancement, après reboot (récepteur du plugin) et changement de fuseau.
  Future<void> reconcile(List<ProjectSnapshot> projects, {required bool showAmounts}) async {
    if (!_ready) return;
    try {
      final now = DateTime.now();
      final desired = planReminders(projects, now: now, showAmounts: showAmounts);
      final pending = await _plugin.pendingNotificationRequests();
      final diff = diffReminders(pending.map((p) => p.id), desired);
      for (final id in diff.toCancel) {
        await _plugin.cancel(id: id);
      }
      for (final r in diff.toSchedule) {
        final when = tz.TZDateTime(tz.local, r.date.year, r.date.month, r.date.day, r.hour, r.minute);
        await _plugin.zonedSchedule(
          id: r.id,
          scheduledDate: when,
          title: r.title,
          body: r.body,
          payload: r.projectId,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              channelId,
              'Rappels d’épargne',
              channelDescription: 'Rappels locaux des échéances que vous avez planifiées.',
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              visibility: NotificationVisibility.private,
              category: AndroidNotificationCategory.reminder,
              sound: RawResourceAndroidNotificationSound('reminder'),
              icon: 'ic_stat_epargne',
            ),
          ),
        );
      }
    } on Object catch (e) {
      debugPrint('Réconciliation des rappels ignorée : ${e.runtimeType}');
    }
  }

  Future<void> cancelAll() async {
    if (_ready) await _plugin.cancelAll();
  }
}
