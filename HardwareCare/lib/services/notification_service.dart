import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/device_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'hardwarecare_channel',
    'Pengingat Maintenance',
    channelDescription: 'Notifikasi pengingat jadwal maintenance device',
    importance: Importance.max,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );

  static const NotificationDetails _notificationDetails =
      NotificationDetails(android: _androidDetails);

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidInit);

    await _notificationsPlugin.initialize(initSettings);

    // Minta izin notifikasi pada Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static int _getSafeId(String deviceId) {
    return deviceId.hashCode & 0x7FFFFFFF;
  }

  /// Menampilkan notifikasi pop-up langsung (untuk tambah device, hapus device, atau tenggat <= 7 hari)
  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await _notificationsPlugin.show(
      id,
      title,
      body,
      _notificationDetails,
    );
  }

  /// Menjadwalkan pengingat otomatis H-7 sebelum jadwal maintenance
  static Future<void> scheduleSevenDayReminder(
    DeviceModel laptop, {
    String userName = 'Aphro',
  }) async {
    final int notifId = _getSafeId(laptop.id);

    // Batalkan jadwal lama untuk device ini jika ada
    await _notificationsPlugin.cancel(notifId);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(
      laptop.nextMaintenanceDate.year,
      laptop.nextMaintenanceDate.month,
      laptop.nextMaintenanceDate.day,
    );

    final int daysLeft = targetDate.difference(today).inDays;

    // Jika sisa waktu sudah <= 7 hari, langsung munculkan pengingat hari ini
    if (daysLeft <= 7) {
      final int displayDays = daysLeft < 0 ? 0 : daysLeft;
      await showInstantNotification(
        id: notifId,
        title: 'Pengingat Maintenance HardwareCare',
        body:
            'Hai $userName ~!, sisa waktu maintenance device “${laptop.name}” kamu sisa $displayDays hari lagi nih, yuk segera maintenance jangan sampai terlambat 🗿',
      );
      return;
    }

    // Jika masih > 7 hari, jadwalkan pop-up otomatis tepat pada H-7 pukul 09:00 WIB
    final DateTime hMinusSeven = targetDate.subtract(const Duration(days: 7));
    final tz.TZDateTime scheduledTime = tz.TZDateTime(
      tz.local,
      hMinusSeven.year,
      hMinusSeven.month,
      hMinusSeven.day,
      9,
      0,
    );

    if (scheduledTime.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notificationsPlugin.zonedSchedule(
        notifId,
        'Pengingat Maintenance HardwareCare',
        'Hai $userName ~!, sisa waktu maintenance device “${laptop.name}” kamu sisa 7 hari lagi nih, yuk segera maintenance jangan sampai terlambat 🗿',
        scheduledTime,
        _notificationDetails,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Membatalkan pengingat terjadwal saat device dihapus
  static Future<void> cancelReminder(String deviceId) async {
    await _notificationsPlugin.cancel(_getSafeId(deviceId));
  }
}