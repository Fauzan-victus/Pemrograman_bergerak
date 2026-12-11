import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/device_model.dart';
import '../models/maintenance_model.dart';
import '../services/notification_service.dart';
import '../utils/instant_page_route.dart';
import 'add_laptop_page.dart';
import 'checklist_page.dart';
import 'edit_laptop_page.dart';
import 'edit_profile_page.dart';
import 'history_page.dart';
import 'login_overlay.dart';
import 'notification_page.dart';
import 'notification_settings_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  List<DeviceModel> laptops = [];
  List<MaintenanceHistory> histories = [];
  List<String> activityNotifications = [];

  int _unreadActivityCount = 0;
  final Set<String> _acknowledgedDeadlineIds = {};

  bool _isLoggedIn = false;
  String _currentUserEmail = '';

  String _userName = 'Aphro ~';
  String _userHandle = '@aphro_only1';
  String _userBio = 'Tujuan utama adalah Collecting waifu’s';
  File? _avatarFile;
  File? _bannerFile;

  // Status Pengaturan Notifikasi
  bool _reminderH7Enabled = true;
  bool _activityNotifEnabled = true;
  bool _soundNotifEnabled = true;
  bool _vibrationNotifEnabled = true;

  OverlayEntry? _activeBannerEntry;

  String get _cleanNotifName => _userName.replaceAll('~', '').trim();

  String _getKey(String baseKey) {
    if (_currentUserEmail == 'aphro@gmail.com') {
      return baseKey;
    }
    return '${baseKey}_$_currentUserEmail';
  }

  @override
  void initState() {
    super.initState();
    NotificationService.onInAppBanner = _showInAppPopupBanner;
    _loadDataFromStorage();
  }

  @override
  void dispose() {
    if (NotificationService.onInAppBanner == _showInAppPopupBanner) {
      NotificationService.onInAppBanner = null;
    }
    _removeActiveBanner();
    super.dispose();
  }

  void _removeActiveBanner() {
    _activeBannerEntry?.remove();
    _activeBannerEntry = null;
  }

  /// Menampilkan spanduk pop-up melayang dari atas layar (mirip pop-up WhatsApp/SMS)
  void _showInAppPopupBanner(String title, String body) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _removeActiveBanner();

      if (_vibrationNotifEnabled) {
        HapticFeedback.mediumImpact();
      }

      late OverlayEntry entry;
      entry = OverlayEntry(
        builder: (ctx) => _FloatingHeadsUpBanner(
          title: title,
          body: body,
          onDismissed: () {
            if (_activeBannerEntry == entry) {
              _removeActiveBanner();
            }
          },
          onTap: () {
            if (_activeBannerEntry == entry) {
              _removeActiveBanner();
            }
            if (mounted) {
              setState(() {
                _selectedIndex = 2;
                _markNotificationsAsRead();
              });
            }
          },
        ),
      );

      _activeBannerEntry = entry;
      Overlay.of(context, rootOverlay: true).insert(entry);
    });
  }

  // 1. Memuat data berdasarkan Akun yang sedang Login
  Future<void> _loadDataFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final bool loggedIn = prefs.getBool('is_logged_in') ?? false;
    final String email = prefs.getString('logged_in_email') ?? '';

    setState(() {
      _isLoggedIn = loggedIn;
      _currentUserEmail = email;

      if (_isLoggedIn) {
        final String? laptopsJson = prefs.getString(_getKey('saved_laptops'));
        final String? historiesJson = prefs.getString(_getKey('saved_histories'));
        final String? notificationsJson = prefs.getString(_getKey('saved_notifications'));
        final List<String> savedAcknowledged =
            prefs.getStringList(_getKey('saved_acknowledged_ids')) ?? [];
        final int savedUnreadCount = prefs.getInt(_getKey('saved_unread_count')) ?? 0;

        if (laptopsJson != null) {
          final List decoded = jsonDecode(laptopsJson);
          laptops = decoded.map((item) => DeviceModel.fromJson(item)).toList();
        } else {
          laptops = [];
        }

        if (historiesJson != null) {
          final List decoded = jsonDecode(historiesJson);
          histories = decoded.map((item) => MaintenanceHistory.fromJson(item)).toList();
        } else {
          histories = [];
        }

        if (notificationsJson != null) {
          final List decoded = jsonDecode(notificationsJson);
          activityNotifications = List<String>.from(decoded);
        } else {
          activityNotifications = [];
        }

        _acknowledgedDeadlineIds.clear();
        _acknowledgedDeadlineIds.addAll(savedAcknowledged);
        _unreadActivityCount = savedUnreadCount;

        if (_currentUserEmail == 'aphro@gmail.com') {
          _userName = prefs.getString(_getKey('saved_user_name')) ?? 'Aphro ~';
          _userHandle = prefs.getString(_getKey('saved_user_handle')) ?? '@aphro_only1';
          _userBio = prefs.getString(_getKey('saved_user_bio')) ?? 'Tujuan utama adalah Collecting waifu’s';
        } else {
          final String fallbackName =
              _currentUserEmail.isNotEmpty ? _currentUserEmail.split('@').first : 'Pengguna';
          _userName = prefs.getString(_getKey('saved_user_name')) ?? fallbackName;
          _userHandle = prefs.getString(_getKey('saved_user_handle')) ?? '@${fallbackName.toLowerCase()}';
          _userBio = prefs.getString(_getKey('saved_user_bio')) ?? 'Pengguna Baru HardwareCare';
        }

        final String? avatarPath = prefs.getString(_getKey('saved_avatar_path'));
        final String? bannerPath = prefs.getString(_getKey('saved_banner_path'));

        if (avatarPath != null && avatarPath.isNotEmpty && File(avatarPath).existsSync()) {
          _avatarFile = File(avatarPath);
        } else {
          _avatarFile = null;
        }

        if (bannerPath != null && bannerPath.isNotEmpty && File(bannerPath).existsSync()) {
          _bannerFile = File(bannerPath);
        } else {
          _bannerFile = null;
        }

        final bool added = _checkAndAddDeadlineNotifications();
        if (added) {
          _saveDataToStorage();
        }
      } else {
        laptops = [];
        histories = [];
        activityNotifications = [];
        _acknowledgedDeadlineIds.clear();
        _unreadActivityCount = 0;
        _avatarFile = null;
        _bannerFile = null;
      }
    });
  }

  // 2. Generator Notifikasi Dinamis H-7, Batas Hari Ini, hingga Terlewat
  bool _checkAndAddDeadlineNotifications({bool showBanner = true}) {
    if (!_activityNotifEnabled || laptops.isEmpty) return false;
    bool hasNewNotif = false;

    for (final laptop in laptops) {
      final int daysLeft = _getDaysLeft(laptop.nextMaintenanceDate);

      if (daysLeft <= 7) {
        String notifText;
        if (daysLeft > 0) {
          notifText =
              'Hai $_cleanNotifName~!, sisa waktu maintenance device “${laptop.name}” kamu sisa $daysLeft hari lagi nih, yuk segera maintenance jangan sampai terlambat 🗿';
        } else if (daysLeft == 0) {
          notifText =
              'Hai $_cleanNotifName~!, device “${laptop.name}” kamu telah memasuki batas waktu maintenance hari ini, yuk segera lakukan maintenance 🗿';
        } else {
          final int overdueDays = daysLeft.abs();
          notifText =
              'Hai $_cleanNotifName~!, device “${laptop.name}” telah melewati batas waktu maintenance $overdueDays hari, yuk segera lakukan maintenance agar laptop kamu tetap prima 🗿';
        }

        if (!activityNotifications.contains(notifText)) {
          activityNotifications.insert(0, notifText);
          if (_selectedIndex != 2) {
            _unreadActivityCount++;
          }
          hasNewNotif = true;

          NotificationService.showInstantNotification(
            id: (laptop.id.hashCode ^ daysLeft) & 0x7FFFFFFF,
            title: 'Pengingat Maintenance HardwareCare',
            body: notifText,
            sound: _soundNotifEnabled,
            vibration: _vibrationNotifEnabled,
            showBanner: showBanner,
          );
        }
      }
    }
    return hasNewNotif;
  }

  // 3. Menyimpan data ke SharedPreferences sesuai Akun yang Aktif
  Future<void> _saveDataToStorage() async {
    final prefs = await SharedPreferences.getInstance();

    if (_isLoggedIn && _currentUserEmail.isNotEmpty) {
      final laptopsJson = jsonEncode(laptops.map((e) => e.toJson()).toList());
      final historiesJson = jsonEncode(histories.map((e) => e.toJson()).toList());
      final notificationsJson = jsonEncode(activityNotifications);

      await prefs.setString(_getKey('saved_laptops'), laptopsJson);
      await prefs.setString(_getKey('saved_histories'), historiesJson);
      await prefs.setString(_getKey('saved_notifications'), notificationsJson);
      await prefs.setStringList(_getKey('saved_acknowledged_ids'), _acknowledgedDeadlineIds.toList());
      await prefs.setInt(_getKey('saved_unread_count'), _unreadActivityCount);

      await prefs.setString(_getKey('saved_user_name'), _userName);
      await prefs.setString(_getKey('saved_user_handle'), _userHandle);
      await prefs.setString(_getKey('saved_user_bio'), _userBio);

      await prefs.setString(_getKey('saved_avatar_path'), _avatarFile?.path ?? '');
      await prefs.setString(_getKey('saved_banner_path'), _bannerFile?.path ?? '');
    }

    await prefs.setBool('is_logged_in', _isLoggedIn);
    await prefs.setString('logged_in_email', _currentUserEmail);
  }

  int _getDaysLeft(DateTime targetDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
    return target.difference(today).inDays;
  }

  int get _totalUnreadNotifications {
    if (_selectedIndex == 2) return 0;

    final int unreadDeadlines = laptops.where((laptop) {
      return _getDaysLeft(laptop.nextMaintenanceDate) <= 7 &&
          !_acknowledgedDeadlineIds.contains(laptop.id);
    }).length;

    return _unreadActivityCount + unreadDeadlines;
  }

  void _markNotificationsAsRead() {
    setState(() {
      _unreadActivityCount = 0;
      for (final laptop in laptops) {
        if (_getDaysLeft(laptop.nextMaintenanceDate) <= 7) {
          _acknowledgedDeadlineIds.add(laptop.id);
        }
      }
    });
    _saveDataToStorage();
  }

  void _deleteLaptop(String id, String laptopName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Device',
          style: GoogleFonts.goldman(fontSize: 16, color: const Color(0xFF333333)),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus "$laptopName" dari pemantauan?',
          style: GoogleFonts.instrumentSans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.instrumentSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                laptops.removeWhere((item) => item.id == id);
                _acknowledgedDeadlineIds.remove(id);
                if (_activityNotifEnabled) {
                  activityNotifications.insert(
                    0,
                    'Device “$laptopName” telah dihapus dari daftar pemantauan.',
                  );
                  if (_selectedIndex != 2) {
                    _unreadActivityCount++;
                  }
                }
              });

              _saveDataToStorage();

              NotificationService.cancelReminder(id);
              if (_activityNotifEnabled) {
                NotificationService.showInstantNotification(
                  id: DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF,
                  title: 'Device Dihapus',
                  body: 'Device “$laptopName” telah dihapus dari daftar pemantauan.',
                  sound: _soundNotifEnabled,
                  vibration: _vibrationNotifEnabled,
                );
              }

              Navigator.pop(ctx);
            },
            child: Text(
              'Hapus',
              style: GoogleFonts.instrumentSans(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddDevice() async {
    final newLaptop = await Navigator.push<DeviceModel>(
      context,
      InstantPageRoute(page: const AddLaptopPage()),
    );

    if (newLaptop != null) {
      setState(() {
        laptops.add(newLaptop);
        if (_activityNotifEnabled) {
          activityNotifications.insert(
            0,
            'Device “${newLaptop.name}” berhasil ditambahkan ke daftar pemantauan.',
          );
          if (_selectedIndex != 2) {
            _unreadActivityCount++;
          }
        }
        _checkAndAddDeadlineNotifications(showBanner: false);
        _selectedIndex = 0;
      });

      _saveDataToStorage();

      if (_activityNotifEnabled) {
        NotificationService.showInstantNotification(
          id: DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF,
          title: 'Device Ditambahkan',
          body: 'Device “${newLaptop.name}” berhasil ditambahkan ke daftar pemantauan.',
          sound: _soundNotifEnabled,
          vibration: _vibrationNotifEnabled,
        );
      }

      if (_reminderH7Enabled) {
        NotificationService.scheduleSevenDayReminder(
          newLaptop,
          userName: _cleanNotifName,
          sound: _soundNotifEnabled,
          vibration: _vibrationNotifEnabled,
          showBanner: false,
        );
      }
    }
  }

  Future<void> _openLoginOverlay() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => const LoginOverlayDialog(),
    );

    if (result != null) {
      final prefs = await SharedPreferences.getInstance();
      final String inputEmail = (result['email'] ?? '').toString().trim().toLowerCase();
      final String inputPassword = (result['password'] ?? '').toString().trim();

      final String accountsJson = prefs.getString('registered_accounts') ?? '{}';
      final Map<String, dynamic> registeredAccounts = jsonDecode(accountsJson);

      if (inputEmail == 'aphro@gmail.com') {
        if (inputPassword != '12345678') {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Password untuk akun aphro@gmail.com salah!',
                style: GoogleFonts.instrumentSans(),
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      } else if (registeredAccounts.containsKey(inputEmail)) {
        final String savedPassword = registeredAccounts[inputEmail]['password'] ?? '';
        if (inputPassword != savedPassword) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Password salah! Silakan periksa kembali password Anda.',
                style: GoogleFonts.instrumentSans(),
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      } else {
        // Tolak login jika akun belum pernah didaftarkan
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Akun belum terdaftar. Silakan klik "Create an account" terlebih dahulu.',
              style: GoogleFonts.instrumentSans(),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      await prefs.setBool('is_logged_in', true);
      await prefs.setString('logged_in_email', inputEmail);

      await _loadDataFromStorage();
    }
  }

  Future<void> _openEditProfilePage() async {
    final result = await Navigator.push(
      context,
      InstantPageRoute(
        page: EditProfilePage(
          currentName: _userName,
          currentHandle: _userHandle,
          currentBio: _userBio,
          currentAvatar: _avatarFile,
          currentBanner: _bannerFile,
        ),
      ),
    );

    if (result != null) {
      if (result.containsKey('switchTab')) {
        setState(() {
          _selectedIndex = result['switchTab'] as int;
          if (_selectedIndex == 2) {
            _markNotificationsAsRead();
          }
        });
        return;
      }

      setState(() {
        _userName = result['name'] ?? _userName;
        _userHandle = result['handle'] ?? _userHandle;
        _userBio = result['bio'] ?? _userBio;
        _avatarFile = result['avatarFile'] as File?;
        _bannerFile = result['bannerFile'] as File?;
      });

      _saveDataToStorage();
    }
  }

  Future<void> _handleLogout() async {
    await _saveDataToStorage();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.setString('logged_in_email', '');

    setState(() {
      _isLoggedIn = false;
      _currentUserEmail = '';
      laptops.clear();
      histories.clear();
      activityNotifications.clear();
      _acknowledgedDeadlineIds.clear();
      _unreadActivityCount = 0;
      _avatarFile = null;
      _bannerFile = null;
      _userName = 'Aphro ~';
      _userHandle = '@aphro_only1';
      _userBio = 'Tujuan utama adalah Collecting waifu’s';
    });
  }

  Future<void> _handleDeleteAccount() async {
    if (_currentUserEmail.isEmpty) return;

    // Lindungi akun utama agar tidak terhapus
    if (_currentUserEmail == 'aphro@gmail.com') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Akun utama (aphro@gmail.com) tidak dapat dihapus.',
            style: GoogleFonts.instrumentSans(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Batalkan semua jadwal pengingat notifikasi untuk device di akun ini
    for (final laptop in laptops) {
      await NotificationService.cancelReminder(laptop.id);
    }

    final prefs = await SharedPreferences.getInstance();

    // Hapus kredensial akun dari daftar registered_accounts
    final String accountsJson = prefs.getString('registered_accounts') ?? '{}';
    final Map<String, dynamic> registeredAccounts = jsonDecode(accountsJson);
    registeredAccounts.remove(_currentUserEmail);
    await prefs.setString('registered_accounts', jsonEncode(registeredAccounts));

    // Hapus seluruh data penyimpanan milik akun ini
    final List<String> keysToRemove = [
      _getKey('saved_laptops'),
      _getKey('saved_histories'),
      _getKey('saved_notifications'),
      _getKey('saved_acknowledged_ids'),
      _getKey('saved_unread_count'),
      _getKey('saved_user_name'),
      _getKey('saved_user_handle'),
      _getKey('saved_user_bio'),
      _getKey('saved_avatar_path'),
      _getKey('saved_banner_path'),
    ];

    for (final key in keysToRemove) {
      await prefs.remove(key);
    }

    await prefs.setBool('is_logged_in', false);
    await prefs.setString('logged_in_email', '');

    if (!mounted) return;
    setState(() {
      _isLoggedIn = false;
      _currentUserEmail = '';
      laptops.clear();
      histories.clear();
      activityNotifications.clear();
      _acknowledgedDeadlineIds.clear();
      _unreadActivityCount = 0;
      _avatarFile = null;
      _bannerFile = null;
      _userName = 'Aphro ~';
      _userHandle = '@aphro_only1';
      _userBio = 'Tujuan utama adalah Collecting waifu’s';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Akun berhasil dihapus secara permanen.',
          style: GoogleFonts.instrumentSans(),
        ),
        backgroundColor: const Color(0xFF333333),
      ),
    );
  }

  Future<void> _switchToAccount(String targetEmail) async {
    final normalizedEmail = targetEmail.trim().toLowerCase();
    if (normalizedEmail == _currentUserEmail) return;

    // Simpan data akun yang sedang aktif sebelum berpindah
    await _saveDataToStorage();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('logged_in_email', normalizedEmail);

    await _loadDataFromStorage();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Berhasil beralih ke akun $_userName',
          style: GoogleFonts.instrumentSans(),
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF333333),
      ),
    );
  }

  Future<void> _openSwitchAccountSheet() async {
    final prefs = await SharedPreferences.getInstance();
    final String accountsJson = prefs.getString('registered_accounts') ?? '{}';
    final Map<String, dynamic> registeredAccounts = jsonDecode(accountsJson);

    // Kumpulkan daftar seluruh akun (akun utama + akun terdaftar + akun aktif)
    final List<String> allEmails = ['aphro@gmail.com'];
    for (final email in registeredAccounts.keys) {
      final clean = email.trim().toLowerCase();
      if (clean.isNotEmpty && !allEmails.contains(clean)) {
        allEmails.add(clean);
      }
    }
    if (_currentUserEmail.isNotEmpty && !allEmails.contains(_currentUserEmail)) {
      allEmails.add(_currentUserEmail);
    }

    // Siapkan metadata tampilan masing-masing akun
    final List<Map<String, dynamic>> accountItems = allEmails.map((email) {
      final bool isMain = email == 'aphro@gmail.com';
      final String prefix = isMain ? '' : '_$email';

      final String fallbackName = isMain
          ? 'Aphro ~'
          : (registeredAccounts[email]?['name']?.toString() ?? email.split('@').first);
      final String name = prefs.getString('saved_user_name$prefix') ?? fallbackName;
      final String handle = prefs.getString('saved_user_handle$prefix') ??
          (isMain ? '@aphro_only1' : '@${fallbackName.toLowerCase().replaceAll(RegExp(r'\s+'), '_')}');
      final String? avatarPath = prefs.getString('saved_avatar_path$prefix');
      final File? avatar = (avatarPath != null && avatarPath.isNotEmpty && File(avatarPath).existsSync())
          ? File(avatarPath)
          : null;

      return {
        'email': email,
        'name': name,
        'handle': handle,
        'avatar': avatar,
      };
    }).toList();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle bar atas
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD0D0D0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Beralih Akun',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.goldman(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 16),

                // Daftar akun tersimpan
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: accountItems.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = accountItems[index];
                      final String email = item['email'];
                      final String name = item['name'];
                      final String handle = item['handle'];
                      final File? avatar = item['avatar'];
                      final bool isActive = email == _currentUserEmail;

                      return InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          if (!isActive) {
                            _switchToAccount(email);
                          }
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFFB4C3C2).withValues(alpha: 0.25)
                                : const Color(0xFFF7F8F8),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isActive ? const Color(0xFF333333) : const Color(0xFFE0E0E0),
                              width: isActive ? 1.3 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: const Color(0xFFE4E8E8),
                                backgroundImage: avatar != null ? FileImage(avatar) : null,
                                child: avatar == null
                                    ? const Icon(Icons.person, color: Color(0xFF333333), size: 22)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.goldman(
                                        fontSize: 14,
                                        color: const Color(0xFF181818),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$handle • $email',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 11.5,
                                        color: const Color(0xFF6E6E6E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (isActive)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF333333),
                                  size: 22,
                                )
                              else
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: Color(0xFF9E9E9E),
                                  size: 15,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Tombol Tambah / Login ke Akun Baru
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openLoginOverlay();
                    },
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 18, color: Colors.black),
                    label: Text(
                      'Tambah / Masuk Akun Lain',
                      style: GoogleFonts.goldman(
                        fontSize: 13.5,
                        color: Colors.black,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB4C3C2),
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool showStandardHeader = !(_selectedIndex == 3 && _isLoggedIn);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF333333),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
                child: Column(
                  children: [
                    if (showStandardHeader) _buildHomeHeader(),
                    Expanded(child: _buildBodyByIndex()),
                  ],
                ),
              ),
            ),
          ),

          _buildCustomBottomNav(),
        ],
      ),
    );
  }

  Widget _buildHomeHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.25),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/logo_hc.png',
                      width: 48,
                      height: 30,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 46,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF333333),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'HC',
                            style: GoogleFonts.goldman(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'HardwareCare',
                      style: GoogleFonts.goldman(
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF333333),
                      ),
                    ),
                  ],
                ),

                if (_selectedIndex == 0)
                  GestureDetector(
                    onTap: _openAddDevice,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.25),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.black,
                        size: 22,
                      ),
                    ),
                  ),

                if (_selectedIndex == 2)
                  GestureDetector(
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        InstantPageRoute(
                          page: NotificationSettingsPage(
                            initialReminderH7: _reminderH7Enabled,
                            initialActivityNotif: _activityNotifEnabled,
                            initialSound: _soundNotifEnabled,
                            initialVibration: _vibrationNotifEnabled,
                          ),
                        ),
                      );

                      if (result != null) {
                        setState(() {
                          _reminderH7Enabled = result['reminderH7'] ?? true;
                          _activityNotifEnabled = result['activityNotif'] ?? true;
                          _soundNotifEnabled = result['sound'] ?? true;
                          _vibrationNotifEnabled = result['vibration'] ?? true;
                        });
                      }
                    },
                    child: const Icon(
                      Icons.settings_outlined,
                      color: Color(0xFF333333),
                      size: 24,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBodyByIndex() {
    switch (_selectedIndex) {
      case 0:
        return _buildBerandaContent();
      case 1:
        return HistoryPage(
          historyList: histories,
          onDeleteHistory: (item) {
            setState(() {
              histories.removeWhere((h) => h.date == item.date);
            });
            _saveDataToStorage();
          },
        );
      case 2:
        return NotificationPage(
          activityNotifications: activityNotifications,
        );
      case 3:
        return ProfilePage(
          isLoggedIn: _isLoggedIn,
          userName: _userName,
          userHandle: _userHandle,
          userBio: _userBio,
          avatarFile: _avatarFile,
          bannerFile: _bannerFile,
          laptops: laptops,
          onLoginTap: _openLoginOverlay,
          onEditProfileTap: _openEditProfilePage,
          onSwitchAccountTap: _openSwitchAccountSheet,
          onLogoutTap: _handleLogout,
          onDeleteAccountTap: _handleDeleteAccount,
        );
      default:
        return _buildBerandaContent();
    }
  }

  Widget _buildBerandaContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 21, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daftar device dipantau',
            style: GoogleFonts.goldman(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: laptops.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 30),
                      child: SizedBox(
                        width: 270,
                        child: Text(
                          'Belum ada device yang dipantau Klik tombol “+”untuk menambahkan',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 16,
                            height: 20 / 16,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFFB4C3C2),
                          ),
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: laptops.length,
                    itemBuilder: (context, index) {
                      return _buildLaptopCard(laptops[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLaptopCard(DeviceModel laptop) {
    int daysLeft = _getDaysLeft(laptop.nextMaintenanceDate);

    int totalDays = laptop.intervalMonths * 30;
    if (totalDays <= 0) totalDays = 180;

    double progress = (daysLeft / totalDays).clamp(0.0, 1.0);

    String daysLeftText;
    if (daysLeft > 0) {
      daysLeftText = '$daysLeft Hari lagi';
    } else if (daysLeft == 0) {
      daysLeftText = 'Batas hari ini';
    } else {
      daysLeftText = 'Lewat ${daysLeft.abs()} Hari';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(20, 26, 16, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color.fromRGBO(0, 0, 0, 0.06),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.15),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.laptop_rounded,
                size: 50,
                color: Color(0xFF333333),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        laptop.name,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 15,
                          height: 18 / 15,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        laptop.brandModel,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 10,
                          height: 12 / 10,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () async {
                        final updatedLaptop = await Navigator.push<DeviceModel>(
                          context,
                          InstantPageRoute(
                            page: EditLaptopPage(laptop: laptop),
                          ),
                        );
                        if (updatedLaptop != null) {
                          setState(() {
                            int index = laptops.indexWhere((item) => item.id == updatedLaptop.id);
                            if (index != -1) {
                              laptops[index] = updatedLaptop;
                              _acknowledgedDeadlineIds.remove(updatedLaptop.id);
                            }
                          });

                          _checkAndAddDeadlineNotifications();
                          _saveDataToStorage();

                          if (_reminderH7Enabled) {
                            NotificationService.scheduleSevenDayReminder(
                              updatedLaptop,
                              userName: _cleanNotifName,
                              sound: _soundNotifEnabled,
                              vibration: _vibrationNotifEnabled,
                              showBanner: false,
                            );
                          }
                        }
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.black,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => _deleteLaptop(laptop.id, laptop.name),
                      borderRadius: BorderRadius.circular(6),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.black,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Jadwal : ${laptop.nextMaintenanceDate.day.toString().padLeft(2, '0')}-${laptop.nextMaintenanceDate.month.toString().padLeft(2, '0')}-${laptop.nextMaintenanceDate.year}',
                style: GoogleFonts.instrumentSans(
                  fontSize: 10,
                  height: 12 / 10,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF757575),
                ),
              ),
              Text(
                daysLeftText,
                style: GoogleFonts.instrumentSans(
                  fontSize: 10,
                  height: 12 / 10,
                  fontWeight: FontWeight.w400,
                  color: daysLeft <= 0 ? Colors.redAccent : const Color(0xFF757575),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: const Color(0xFFB4C3C2),
              valueColor: AlwaysStoppedAnimation<Color>(
                daysLeft <= 0 ? Colors.redAccent : Colors.black,
              ),
            ),
          ),

          const SizedBox(height: 29),

          SizedBox(
            width: 268,
            height: 39,
            child: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  InstantPageRoute(
                    page: ChecklistPage(laptop: laptop),
                  ),
                );
                if (result != null) {
                  DeviceModel updatedLaptop = result['updatedLaptop'];
                  MaintenanceHistory historyItem = result['history'];

                  setState(() {
                    int index = laptops.indexWhere((item) => item.id == updatedLaptop.id);
                    if (index != -1) {
                      laptops[index] = updatedLaptop;
                      _acknowledgedDeadlineIds.remove(updatedLaptop.id);
                    }
                    activityNotifications.removeWhere(
                      (msg) => msg.contains('device “${updatedLaptop.name}”'),
                    );
                    histories.insert(0, historyItem);

                    if (_activityNotifEnabled) {
                      activityNotifications.insert(
                        0,
                        'Maintenance “${updatedLaptop.name}” telah selesai dilakukan dan masuk ke riwayat.',
                      );
                      if (_selectedIndex != 2) {
                        _unreadActivityCount++;
                      }
                    }
                  });

                  _saveDataToStorage();

                  if (_activityNotifEnabled) {
                    NotificationService.showInstantNotification(
                      id: DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF,
                      title: 'Maintenance Selesai',
                      body: 'Maintenance untuk “${updatedLaptop.name}” telah selesai dicatat dalam riwayat.',
                      sound: _soundNotifEnabled,
                      vibration: _vibrationNotifEnabled,
                    );
                  }

                  if (_reminderH7Enabled) {
                    NotificationService.scheduleSevenDayReminder(
                      updatedLaptop,
                      userName: _cleanNotifName,
                      sound: _soundNotifEnabled,
                      vibration: _vibrationNotifEnabled,
                      showBanner: false,
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB4C3C2),
                foregroundColor: Colors.black,
                elevation: 2,
                shadowColor: const Color.fromRGBO(0, 0, 0, 0.25),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.build,
                    size: 16,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Maintenance',
                    style: GoogleFonts.goldman(
                      fontSize: 16,
                      height: 19 / 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomBottomNav() {
    return SafeArea(
      top: false,
      child: Container(
        height: 76,
        color: const Color(0xFF333333),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _buildNavItem(index: 0, icon: Icons.home_rounded, label: 'Beranda'),
            _buildNavItem(index: 1, icon: Icons.history_rounded, label: 'Riwayat'),
            _buildNavItem(
              index: 2,
              icon: Icons.notifications_rounded,
              label: 'Notifikasi',
              badgeCount: _totalUnreadNotifications,
            ),
            _buildNavItem(index: 3, icon: Icons.account_circle_outlined, label: 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIconWithBadge({
    required IconData icon,
    required Color color,
    required double size,
    required int badgeCount,
  }) {
    if (badgeCount <= 0) {
      return Icon(icon, color: color, size: size);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, color: color, size: size),
        Positioned(
          top: -3,
          right: -6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFE53935),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF333333),
                width: 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              badgeCount > 99 ? '99+' : '$badgeCount',
              style: GoogleFonts.instrumentSans(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    int badgeCount = 0,
  }) {
    final bool isSelected = _selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedIndex = index;
            if (index == 2) {
              _markNotificationsAsRead();
            }
          });
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (isSelected)
              ClipPath(
                clipper: _TrapezoidClipper(),
                child: Container(
                  width: 62,
                  height: 46,
                  color: Colors.white,
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: _buildNavIconWithBadge(
                      icon: icon,
                      color: const Color(0xFF333333),
                      size: 27,
                      badgeCount: badgeCount,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 46,
                child: Center(
                  child: _buildNavIconWithBadge(
                    icon: icon,
                    color: Colors.white,
                    size: 26,
                    badgeCount: badgeCount,
                  ),
                ),
              ),
            const SizedBox(height: 5),
            Text(
              label,
              style: GoogleFonts.goldman(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget Spanduk Pop-Up Melayang (Heads-Up Notification Banner)
class _FloatingHeadsUpBanner extends StatefulWidget {
  final String title;
  final String body;
  final VoidCallback onDismissed;
  final VoidCallback onTap;

  const _FloatingHeadsUpBanner({
    required this.title,
    required this.body,
    required this.onDismissed,
    required this.onTap,
  });

  @override
  State<_FloatingHeadsUpBanner> createState() => _FloatingHeadsUpBannerState();
}

class _FloatingHeadsUpBannerState extends State<_FloatingHeadsUpBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  Timer? _autoHideTimer;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
    _autoHideTimer = Timer(const Duration(seconds: 4), _closeBanner);
  }

  Future<void> _closeBanner() async {
    if (_isClosing) return;
    _isClosing = true;
    _autoHideTimer?.cancel();
    if (mounted) {
      await _controller.reverse();
    }
    widget.onDismissed();
  }

  @override
  void dispose() {
    _autoHideTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top + 8;

    return Positioned(
      top: topPadding,
      left: 14,
      right: 14,
      child: SlideTransition(
        position: _slideAnimation,
        child: Dismissible(
          key: UniqueKey(),
          direction: DismissDirection.up,
          onDismissed: (_) {
            _autoHideTimer?.cancel();
            widget.onDismissed();
          },
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () {
                _autoHideTimer?.cancel();
                widget.onTap();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF262626),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                    width: 1,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.35),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Image.asset(
                        'assets/images/logo_hc.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Text(
                              'HC',
                              style: GoogleFonts.goldman(
                                color: const Color(0xFF333333),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.goldman(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Text(
                                'Baru saja',
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 10,
                                  color: const Color(0xFFB4C3C2),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 12.5,
                              height: 1.35,
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrapezoidClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    const double radius = 7.0;

    path.moveTo(0, 0);
    path.lineTo(size.width, 0);

    path.lineTo(size.width * 0.77 + radius * 0.5, size.height - radius);

    path.quadraticBezierTo(
      size.width * 0.77,
      size.height,
      size.width * 0.77 - radius,
      size.height,
    );

    path.lineTo(size.width * 0.23 + radius, size.height);

    path.quadraticBezierTo(
      size.width * 0.23,
      size.height,
      size.width * 0.23 - radius * 0.5,
      size.height - radius,
    );

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}