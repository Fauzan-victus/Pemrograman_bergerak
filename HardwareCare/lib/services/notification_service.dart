import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/device_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Callback untuk menampilkan spanduk pop-up melayang di dalam aplikasi (foreground)
  static void Function(String title, String body)? onInAppBanner;

  static NotificationDetails _buildNotificationDetails({
    required String body,
    bool sound = true,
    bool vibration = true,
  }) {
    final String channelId =
        'hardwarecare_headsup_v3_${sound ? 's1' : 's0'}_${vibration ? 'v1' : 'v0'}';

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      'Notifikasi Pop-Up HardwareCare',
      channelDescription: 'Notifikasi pop-up pengingat dan aktivitas maintenance',
      importance: Importance.max,
      priority: Priority.max,
      category: AndroidNotificationCategory.message,
      playSound: sound,
      enableVibration: vibration,
      visibility: NotificationVisibility.public,
      ticker: 'HardwareCare',
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(body),
    );

    return NotificationDetails(android: androidDetails);
  }

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidInit);

    await _notificationsPlugin.initialize(initSettings);

    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    // Minta izin notifikasi pada Android 13+
    await androidPlugin?.requestNotificationsPermission();

    // Daftarkan channel utama secara eksplisit dengan Importance.max saat startup
    const AndroidNotificationChannel defaultChannel = AndroidNotificationChannel(
      'hardwarecare_headsup_v3_s1_v1',
      'Notifikasi Pop-Up HardwareCare',
      description: 'Notifikasi pop-up pengingat dan aktivitas maintenance',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await androidPlugin?.createNotificationChannel(defaultChannel);
  }

  static int _getSafeId(String deviceId) {
    return deviceId.hashCode & 0x7FFFFFFF;
  }

  /// Menampilkan notifikasi pop-up (in-app floating banner + notifikasi bar Android)
  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    bool sound = true,
    bool vibration = true,
    bool showBanner = true,
  }) async {
    if (showBanner) {
      onInAppBanner?.call(title, body);
    }

    await _notificationsPlugin.show(
      id,
      title,
      body,
      _buildNotificationDetails(
        body: body,
        sound: sound,
        vibration: vibration,
      ),
    );
  }

  /// Menjadwalkan pengingat pop-up otomatis H-7 sebelum jadwal maintenance
  static Future<void> scheduleSevenDayReminder(
    DeviceModel laptop, {
    String userName = 'Aphro',
    bool sound = true,
    bool vibration = true,
    bool showBanner = true,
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
      String bodyText;
      if (daysLeft > 0) {
        bodyText =
            'Hai $userName~!, sisa waktu maintenance device “${laptop.name}” kamu sisa $daysLeft hari lagi nih, yuk segera maintenance jangan sampai terlambat 🗿';
      } else if (daysLeft == 0) {
        bodyText =
            'Hai $userName~!, device “${laptop.name}” kamu telah memasuki batas waktu maintenance hari ini, yuk segera lakukan maintenance 🗿';
      } else {
        final int overdueDays = daysLeft.abs();
        bodyText =
            'Hai $userName~!, device “${laptop.name}” telah melewati batas waktu maintenance $overdueDays hari, yuk segera lakukan maintenance agar laptop kamu tetap prima 🗿';
      }

      await showInstantNotification(
        id: notifId,
        title: 'Pengingat Maintenance HardwareCare',
        body: bodyText,
        sound: sound,
        vibration: vibration,
        showBanner: showBanner,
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
      final String scheduledBody =
          'Hai $userName~!, sisa waktu maintenance device “${laptop.name}” kamu sisa 7 hari lagi nih, yuk segera maintenance jangan sampai terlambat 🗿';

      await _notificationsPlugin.zonedSchedule(
        notifId,
        'Pengingat Maintenance HardwareCare',
        scheduledBody,
        scheduledTime,
        _buildNotificationDetails(
          body: scheduledBody,
          sound: sound,
          vibration: vibration,
        ),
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